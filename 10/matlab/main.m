%% 測った信号の周波数を調べる（MATLAB 用・本格版。説明用の例）
% ずんだもんmatlab研究室 10本目「FFT で周波数を調べる」
%
% CSV の信号を読み、次のことをする。
%   1. 時刻の間隔を確かめて、サンプリング周波数を求める（記録の抜けや欠けがあれば、理由を出して止まる）
%   2. 振幅スペクトルを、窓なしとハン窓の 2 通りで求め、山の周波数と振幅を読む
%   3. 記録が短いときに、読み取りがどれだけずれるかを表にする
%   4. ばらばらな力で揺れているものの共振を、ウェルチ法で 95% 信頼区間つきで調べる
%   5. 表（CSV）・図（PDF と PNG）・使った設定を results に残す
%
% 使い方：このフォルダーを現在のフォルダーにして main と打つ。
%         自分のデータで使うときは、下の「設定」を書きかえる。
% 必要なもの：MATLAB R2022a 以降。追加のツールボックスは使わない。

clearvars
close all

%% 設定
cfg.file           = "sensor.csv";  % 読む CSV
cfg.timeColumn     = "time";        % 時刻の列の名前 [s]
cfg.valueColumn    = "volt";        % 信号の列の名前 [V]
cfg.minAmplitude   = 0.3;           % この振幅以上の山を拾う [V]
cfg.minDistance    = 10;            % これより近い山は、高い方だけを残す [Hz]
cfg.shortSeconds   = [1 0.7 0.5];   % 短く切って試す長さ [s]
cfg.segmentSeconds = 2;             % ウェルチ法の 1 区間の長さ [s]
cfg.resultFolder   = "results";     % 結果を入れるフォルダー

%% 1. 読んで、スペクトルを求める
[x, Fs, t] = readSignal(cfg.file, TimeColumn=cfg.timeColumn, ValueColumn=cfg.valueColumn);
fprintf("%d 点、%.4g 秒、サンプリング周波数 %.6g Hz（わかるのは %.4g Hz まで）\n", numel(x), numel(x)/Fs, Fs, Fs/2)

[f, A] = amplitudeSpectrum(x, Fs, Window="hann");
peaks  = findSpectralPeaks(f, A, cfg.minAmplitude, MinDistance=cfg.minDistance);
disp(peaks)

%% 2. 記録が短いとき：いちばん高い山を、2 通りの読み方でくらべる
n = numel(cfg.shortSeconds);
short = table(cfg.shortSeconds', nan(n, 1), nan(n, 1), nan(n, 1), nan(n, 1), ...
    VariableNames=["seconds" "plainFrequency" "plainAmplitude" "hannFrequency" "hannAmplitude"]);
for k = 1:n
    part = x(1:round(cfg.shortSeconds(k)*Fs));
    [f1, A1] = amplitudeSpectrum(part, Fs);                    % 動画と同じ：窓なし、目盛りのまま
    [f2, A2] = amplitudeSpectrum(part, Fs, Window="hann");     % ハン窓、目盛りの間まで
    p1 = findSpectralPeaks(f1, A1, cfg.minAmplitude, MinDistance=cfg.minDistance);
    p2 = findSpectralPeaks(f2, A2, cfg.minAmplitude, MinDistance=cfg.minDistance);
    short{k, 2:5} = [p1.gridFrequency(1) p1.gridAmplitude(1) p2.frequency(1) p2.amplitude(1)];
end
disp(short)

%% 3. ばらばらな力で揺れているものの共振を調べる
% ここではデータのかわりに、80 Hz で共振する部品の揺れをまねる（毎回同じ乱数。60 秒ぶん）
rng(10, "twister")
[vib, truth] = makeVibration(Fs, 60, 80, 0.985, 0.05);
once  = welchSpectrum(vib, Fs, numel(vib)/Fs);                 % 分けずに、1 回の FFT だけ
[welch, info] = welchSpectrum(vib, Fs, cfg.segmentSeconds);
[~, i1] = max(once.psd);
[~, i2] = max(welch.psd);
[f0, width] = fitResonance(welch.f, welch.psd);
fine = (60:0.001:100)';
[~, i3] = max(truth(fine));
fprintf("いちばん高い点：1 回の FFT %.2f Hz、ウェルチ法 %.2f Hz\n", once.f(i1), welch.f(i2))
fprintf("山の形から：共振 %.2f Hz、幅 %.1f Hz、減衰比 %.3f（まねに使った式の山は %.2f Hz）\n", ...
    f0, width, width/(2*f0), fine(i3))
fprintf("平均した区間 %d 個、自由度 %.0f。分散 %.4f と、密度 × 目盛りの合計 %.4f\n", ...
    info.segments, info.dof, var(vib), sum(welch.psd)*welch.f(2))

%% 4. 図
fig = figure(Units="centimeters", Position=[2 2 15 18], Color="w");
layout = tiledlayout(fig, 3, 1, TileSpacing="compact", Padding="compact");

ax = nexttile(layout);
plot(ax, t, x, "-", LineWidth=1)
xlim(ax, [0 0.4])
xlabel(ax, "時間 [s]")
ylabel(ax, "電圧 [V]")
title(ax, "測った信号（はじめの 0.4 秒）", FontWeight="normal")

ax = nexttile(layout);
hold(ax, "on")
plot(ax, f1, A1, "o-", LineWidth=1, MarkerFaceColor="w")
plot(ax, f2, A2, "s-", LineWidth=1, MarkerFaceColor="w")
plot(ax, p2.frequency, p2.amplitude, "kx", LineWidth=1.5, MarkerSize=9)
xlim(ax, [0 60])
xlabel(ax, "周波数 [Hz]")
ylabel(ax, "振幅 [V]")
title(ax, cfg.shortSeconds(end) + " 秒だけ使ったとき", FontWeight="normal")
legend(ax, ["窓なし" "ハン窓" "目盛りの間まで読んだ山"], Location="northeast", Box="off")

ax = nexttile(layout);
hold(ax, "on")
plot(ax, once.f, once.psd, "-", Color=[0.8 0.8 0.8])
in = welch.f > 0 & welch.f < Fs/2;
fill(ax, [welch.f(in); flipud(welch.f(in))], [welch.lower(in); flipud(welch.upper(in))], ...
    [0 0.45 0.74], FaceAlpha=0.3, EdgeColor="none")
plot(ax, welch.f(in), welch.psd(in), "-", Color=[0 0.45 0.74], LineWidth=1.2)
plot(ax, welch.f(in), truth(welch.f(in)), "k--", LineWidth=1)
ax.YScale = "log";
xlim(ax, [40 120])
ylim(ax, [1e-6 1])
xlabel(ax, "周波数 [Hz]")
ylabel(ax, "密度 [(m/s^2)^2/Hz]")
title(ax, "共振する部品の揺れ（60 秒）", FontWeight="normal")
legend(ax, ["1 回の FFT" "95% 信頼区間" "ウェルチ法" "まねに使った式"], Location="northeast", Box="off")

set(findobj(fig, Type="axes"), FontSize=10, Box="on", XGrid="on", YGrid="on")

%% 5. 表・図・設定を残す
if ~isfolder(cfg.resultFolder)
    mkdir(cfg.resultFolder)
end
writetable(peaks, fullfile(cfg.resultFolder, "peaks.csv"))
writetable(short, fullfile(cfg.resultFolder, "short_record.csv"))
writetable(welch, fullfile(cfg.resultFolder, "welch.csv"))
exportgraphics(fig, fullfile(cfg.resultFolder, "spectrum.pdf"), ContentType="vector")
exportgraphics(fig, fullfile(cfg.resultFolder, "spectrum.png"), Resolution=300)
run = struct("date", string(datetime("now")), "matlab", string(version), "settings", cfg);
writelines(jsonencode(run, PrettyPrint=true), fullfile(cfg.resultFolder, "run_info.json"))
fprintf("%s に保存しました。\n", cfg.resultFolder)

%% この下は、まねのデータを作る関数（自分のデータを使うときは要らない）
function [x, truth] = makeVibration(Fs, seconds, f0, r, sd)
% ばらばらな力（標準偏差 sd）で揺らされ、f0 [Hz] で共振する部品の揺れ。r が 1 に近いほど鋭い
a = [1, -2*r*cos(2*pi*f0/Fs), r^2];
x = filter(1, a, sd*randn(round(seconds*Fs), 1));
z = @(f) exp(2i*pi*f/Fs);
truth = @(f) 2*sd^2/Fs./abs(a(1) + a(2)./z(f) + a(3)./z(f).^2).^2;    % 理論のパワースペクトル密度
end
