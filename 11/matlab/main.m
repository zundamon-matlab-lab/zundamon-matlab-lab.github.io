%% 測定データのノイズを減らす（MATLAB 用・本格版。説明用の例）
% ずんだもんmatlab研究室 11本目「測定データのノイズを減らす」
%
% CSV の信号を読み、次のことをする。
%   1. 飛び出た値だけを見つけて直し、どの点を直したかを表に残す
%   2. 残したい波と消したい波の周波数から、移動平均の窓の幅を決める
%   3. なめらかにする 5 つの方法を、同じ条件でくらべる（弱まり方・ノイズ・遅れ）
%   4. なめらかにした信号・表（CSV）・図（PDF と PNG）・使った設定を results に残す
%
% 使い方：このフォルダーを現在のフォルダーにして main と打つ。
%         自分のデータで使うときは、下の「設定」を書きかえ、「0. 例のデータ」の
%         ばらつきと飛び出た値を足す 3 行と、truth（本当の波）を使う行を消す。
% 必要なもの：MATLAB R2022a 以降。追加のツールボックスは使わない。

clearvars
close all

%% 設定
cfg.file         = "sensor.csv";    % 読む CSV
cfg.timeColumn   = "time";          % 時刻の列の名前 [s]
cfg.valueColumn  = "volt";          % 信号の列の名前 [V]
cfg.keepHz       = 5;               % ここまでの速さの波を残したい [Hz]
cfg.keepRatio    = 0.98;            % 残したい波の振幅を、何倍以上残すか
cfg.removeHz     = 50;              % 消したい波 [Hz]（ないときは [] にする）
cfg.spikeWindow  = 21;              % 飛び出た値を探す窓 [点]
cfg.spikeLimit   = 4;               % ばらつきの何倍より離れたら、飛び出しとするか
cfg.spikeMinimum = 1;               % これより小さい差は、飛び出しとしない [V]
cfg.methods      = ["mean" "gaussian" "quadratic" "median" "past"];   % くらべる方法
cfg.peakSeconds  = 0.02;            % 測りたい、いちばん細い山の幅（半分の高さの所） [s]
cfg.resultFolder = "results";       % 結果を入れるフォルダー

%% 0. 例のデータ（sensor.csv に、ばらつきと、飛び出た値を 3 つ足す）
[x, Fs, t] = readSignal(cfg.file, TimeColumn=cfg.timeColumn, ValueColumn=cfg.valueColumn);
rng(11, "twister")
x = x + 0.05*randn(size(x));
x([201 531 801]) = [4 -4 4];
truth = sin(2*pi*5*t);              % 取り出したい波（例だから答えがわかる）

%% 1. 飛び出た値を直す（なめらかにするより先に）
[clean, isSpike] = removeSpikes(x, cfg.spikeWindow, Threshold=cfg.spikeLimit, MinDeviation=cfg.spikeMinimum);
spikes = table(t(isSpike), x(isSpike), clean(isSpike), VariableNames=["time" "measured" "replaced"]);
fprintf("飛び出た値：%d 点のうち %d 点を直しました。\n", numel(x), nnz(isSpike))
disp(spikes)

%% 2. 窓の幅を決めて、なめらかにする
[window, candidates] = chooseWindow(Fs, cfg.keepHz, cfg.keepRatio, cfg.removeHz);
disp(candidates)
y = smoothSignal(clean, "mean", window);
fprintf("窓の幅は %d 点（%g 秒）にしました。\n", window, window/Fs)

rmse = @(z) sqrt(mean((z - truth).^2));
fprintf("取り出したい波とのずれ（RMSE）：何もしない %.3f、平均だけ %.3f、飛び出しを直してから平均 %.3f\n", ...
    rmse(x), rmse(smoothSignal(x, "mean", window)), rmse(y))

%% 3. 方法をくらべる
probeHz = cfg.removeHz;
if isempty(probeHz)
    probeHz = min(10*cfg.keepHz, 0.4*Fs);
end
comparison = compareSmoothers(cfg.methods, window, Fs, cfg.keepHz, probeHz, cfg.peakSeconds);
disp(comparison)

%% 4. 図
fig = figure(Units="centimeters", Position=[2 2 15 17], Color="w");
layout = tiledlayout(fig, 3, 1, TileSpacing="compact", Padding="compact");

ax = nexttile(layout, [2 1]);
hold(ax, "on")
plot(ax, t, x, "-", Color=[0.7 0.7 0.7])
plot(ax, t(isSpike), x(isSpike), "x", Color=[0.85 0.33 0.1], LineWidth=1.8, MarkerSize=9)
plot(ax, t, y, "-", Color=[0 0.45 0.74], LineWidth=1.8)
xlim(ax, [t(1) t(end)])
ylim(ax, 1.1*max(abs(x))*[-1 1])
xlabel(ax, "時間 [s]")
ylabel(ax, "電圧 [V]")
legend(ax, ["測った信号" "直した、飛び出た値" "移動平均（" + window + " 点）"], ...
    Location="southeast", Box="off")

ax = nexttile(layout);
hold(ax, "on")
f = linspace(0, 100, 1001);
widths = unique([5 window 100]);
styles = ["-" "--" ":"];
for k = 1:numel(widths)
    plot(ax, f, movingAverageGain(f, widths(k), Fs), styles(k), LineWidth=1.5)
end
xline(ax, [cfg.keepHz cfg.removeHz], "-", Color=[0.5 0.5 0.5])
xlabel(ax, "周波数 [Hz]")
ylabel(ax, "振幅が何倍になるか")
legend(ax, "幅 " + widths + " 点", Location="northoutside", Orientation="horizontal", Box="off")

set(findobj(fig, Type="axes"), FontSize=10, Box="on", XGrid="on", YGrid="on")

%% 5. 信号・表・図・設定を残す
if ~isfolder(cfg.resultFolder)
    mkdir(cfg.resultFolder)
end
smoothed = table(t, x, isSpike, y, VariableNames=["time" "measured" "isSpike" "smoothed"]);
writetable(smoothed, fullfile(cfg.resultFolder, "smoothed.csv"))
writetable(spikes, fullfile(cfg.resultFolder, "spikes.csv"))
writetable(comparison, fullfile(cfg.resultFolder, "comparison.csv"))
exportgraphics(fig, fullfile(cfg.resultFolder, "smoothing.pdf"), ContentType="vector")
exportgraphics(fig, fullfile(cfg.resultFolder, "smoothing.png"), Resolution=300)
run = struct("date", string(datetime("now")), "matlab", string(version), "settings", cfg, "window", window);
writelines(jsonencode(run, PrettyPrint=true), fullfile(cfg.resultFolder, "run_info.json"))
fprintf("%s に保存しました。\n", cfg.resultFolder)
