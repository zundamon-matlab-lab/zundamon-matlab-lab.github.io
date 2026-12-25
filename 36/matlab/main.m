%% 測定データの電源ノイズ（50/60 Hz）を取り除く（MATLAB 用・本格版。説明用の例）
% ずんだもんmatlab研究室 36本目「測定データの50 Hzの電源ノイズを取り除く」
%
% CSV の信号を読み、次のことをする。
%   1. 電源のノイズが 50 Hz か 60 Hz かと、どの高調波があるかを自動で調べる
%   2. ノッチフィルター（自作。前から・後ろからかけるので遅れない）と、正弦波を当てはめて
%      引く方法の 2 通りで取り除く
%   3. かける前とかけた後のノイズの大きさ、本当の信号の変わり方を表にする
%   4. 電源の周波数がゆれるとき、どちらの方法がよいかを確かめる
%   5. きれいにした信号・表（CSV）・図（PDF と PNG）・使った設定を results に残す
%
% 使い方：このフォルダーを現在のフォルダーにして main と打つ。
%         自分のデータで使うときは、下の「設定」を書きかえ、「3. 」と「4. 」の節を消す。
% 必要なもの：MATLAB R2022a 以降。Signal Processing Toolbox は使わない。

clearvars
close all

%% 設定
cfg.file         = fullfile("data", "hum.csv");   % 読む CSV
cfg.timeColumn   = "time";                        % 時刻の列の名前 [s]
cfg.valueColumn  = "measured";                    % 信号の列の名前
cfg.method       = "notch";                       % 保存する結果："notch" か "subtract"
cfg.notchWidth   = 2;                             % ノッチの幅 [Hz]
cfg.widths       = [1 2 4 8];                     % くらべるノッチの幅 [Hz]
cfg.resultFolder = "results";                     % 結果を入れるフォルダー

%% 1. 読んで、電源のノイズを探す
[x, Fs, t] = readSignal(cfg.file, TimeColumn=cfg.timeColumn, ValueColumn=cfg.valueColumn);
[f0, hum] = findMains(x, Fs);
if isnan(f0)
    error("main:noHum", "50 Hz・60 Hz のあたりに、目立つ電源ノイズは見つかりませんでした。フィルターは要りません。")
end
fprintf("電源のノイズ：%d Hz（この記録での山は %.3f Hz）\n", round(f0), f0)
disp(hum)

%% 2. 取り除く
notched = removeByNotch(x, Fs, f0, hum.harmonic, cfg.notchWidth);
[subtracted, fittedF0] = subtractSines(x, Fs, f0, hum.harmonic');
y = notched;
if cfg.method == "subtract"
    y = subtracted;
end
[f, before] = hannSpectrum(x, Fs);
[~, after] = hannSpectrum(y, Fs);
hum.afterwards = interp1(f, after, hum.frequency);
fprintf("当てはめた電源の周波数 %.4f Hz\n", fittedF0)
disp(hum(:, ["harmonic" "amplitude" "afterwards"]))

%% 3. 本当の信号とくらべる（この例は、答えの列 truth があるのでできる）
D = readtable(cfg.file);
truth = D.truth;
edge = t < 0.1 | t > t(end) - 0.1;                 % はじめと終わりの 0.1 秒
methods = [{@(z) z}, arrayfun(@(w) {@(z) removeByNotch(z, Fs, f0, hum.harmonic, w)}, cfg.widths), ...
    {@(z) subtractSines(z, Fs, f0, hum.harmonic')}];
name = ["何もしない"; "ノッチ " + cfg.widths' + " Hz"; "正弦波を引く"];
rmse = zeros(numel(name), 1);
edgeRmse = rmse;
change = rmse;
for k = 1:numel(name)
    z = methods{k}(x) - truth;
    rmse(k)     = sqrt(mean(z.^2));                % 本当の信号とのずれ
    edgeRmse(k) = sqrt(mean(z(edge).^2));          % そのうち、両端の 0.1 秒だけ
    change(k)   = max(abs(methods{k}(truth) - truth));   % 本当の信号だけを通したときの、いちばん大きい変化
end
comparison = table(name, rmse, edgeRmse, change);
disp(comparison)

%% 4. 電源の周波数がゆれるとき（まねた 60 秒の記録で確かめる）
wobble = [0 0.01 0.02 0.05 0.1];                   % 周波数が、50 Hz から何 Hz までゆれるか
drift = zeros(numel(wobble), 2);
rng(36, "twister")
tt = (0:1/Fs:60 - 1/Fs)';
slow = sin(2*pi*0.7*tt);
grain = 0.05*randn(size(tt));
for k = 1:numel(wobble)
    phase = 2*pi*50*tt + 20*wobble(k)*sin(2*pi*tt/20);          % 20 秒の周期でゆれる
    z = slow + 0.8*sin(phase) + grain;
    drift(k, 1) = sqrt(mean((removeByNotch(z, Fs, 50, 1, cfg.notchWidth) - slow).^2));
    drift(k, 2) = sqrt(mean((subtractSines(z, Fs, 50, 1) - slow).^2));
end
drift = table(wobble', drift(:, 1), drift(:, 2), VariableNames=["wobble_Hz" "notch" "subtract"]);
disp(drift)

%% 5. 図
fig = figure(Units="centimeters", Position=[2 2 15 18], Color="w");
layout = tiledlayout(fig, 3, 1, TileSpacing="compact", Padding="compact");
blue = [0 0.45 0.74];
red  = [0.85 0.33 0.1];

ax = nexttile(layout);
plot(ax, t, x, "-", Color=[0.75 0.75 0.75])
hold(ax, "on")
plot(ax, t, y, "-", Color=blue, LineWidth=1.5)
plot(ax, t, truth, "k--", LineWidth=1)
xlim(ax, [0.6 1.4])
xlabel(ax, "時間 [s]")
ylabel(ax, "信号")
legend(ax, ["かける前" "かけた後" "本当の信号"], Location="northoutside", Orientation="horizontal", Box="off")

ax = nexttile(layout);
semilogy(ax, f, before, "-", Color=[0.6 0.6 0.6])
hold(ax, "on")
semilogy(ax, f, after, "-", Color=blue, LineWidth=1.2)
xlim(ax, [0 min(4*f0, Fs/2)])
ylim(ax, [1e-4 2])
xlabel(ax, "周波数 [Hz]")
ylabel(ax, "振幅")
legend(ax, ["かける前" "かけた後"], Location="northeast", Box="off")

ax = nexttile(layout);
plot(ax, drift.wobble_Hz, drift.notch, "o-", drift.wobble_Hz, drift.subtract, "s-", ...
    LineWidth=1.2, MarkerFaceColor="w")
ax.ColorOrder = [blue; red];
xlabel(ax, "電源の周波数のゆれ [Hz]")
ylabel(ax, "本当の信号とのずれ")
legend(ax, ["ノッチ（幅 " + cfg.notchWidth + " Hz）" "正弦波を引く"], Location="northwest", Box="off")
set(findobj(fig, Type="axes"), FontSize=10, Box="on", XGrid="on", YGrid="on")

%% 6. 信号・表・図・設定を残す
if ~isfolder(cfg.resultFolder)
    mkdir(cfg.resultFolder)
end
writetable(table(t, x, y, VariableNames=["time" "measured" "cleaned"]), fullfile(cfg.resultFolder, "cleaned.csv"))
writetable(hum, fullfile(cfg.resultFolder, "hum.csv"))
writetable(comparison, fullfile(cfg.resultFolder, "comparison.csv"), Encoding="UTF-8")
exportgraphics(fig, fullfile(cfg.resultFolder, "hum.pdf"), ContentType="vector")
exportgraphics(fig, fullfile(cfg.resultFolder, "hum.png"), Resolution=300)
run = struct("date", string(datetime("now")), "matlab", string(version), "settings", cfg, "mainsHz", f0);
writelines(jsonencode(run, PrettyPrint=true), fullfile(cfg.resultFolder, "run_info.json"))
fprintf("%s に保存しました。\n", cfg.resultFolder)

%% 高調波の数だけ、ノッチフィルターを順にかける
function x = removeByNotch(x, Fs, f0, harmonics, width)
for h = harmonics(:)'
    [b, a] = designNotch(h*f0, width, Fs);
    x = filterForwardBackward(b, a, x);
end
end
