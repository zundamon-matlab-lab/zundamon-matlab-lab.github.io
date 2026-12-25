%% 動画の4つのグラフを、論文の1枚の図にまとめて、決めた大きさで保存する（MATLAB 用・本格版。説明用の例）
% ずんだもんmatlab研究室 14本目「論文・発表に使えるグラフ」
%
% 論文の図は「幅 85 mm、字は 8 ポイント」のように、大きさが決められていることが多い。
%   1. 幅・高さ [mm] と字の大きさを、描く前に決める（あとから縮めると、字も小さくなる）
%   2. 色・線の種類・印を組で変えて、色が見分けにくくても、白黒でもわかるようにする
%   3. (a)(b)… の記号を、位置をそろえて付ける
%   4. PDF・PNG・TIFF に保存し、できたファイルの大きさが決めたとおりかを確かめる
%
% 使い方：このフォルダーを現在のフォルダーにして main と打つ。
%         自分の図で使うときは「設定」を書きかえ、「図」の中身を自分のデータにする。
% 必要なもの：MATLAB R2022a 以降。追加のツールボックスは使わない。

clearvars
close all

%% 設定（大きさ・字・解像度は、出す先の「投稿の手引き」に合わせる）
style = paperStyle(WidthMm=170, HeightMm=120, FontSize=8, LineWidth=1);
cfg.formats    = ["pdf" "png" "tif"];    % 線や字を形のまま残す PDF と、画像の PNG・TIFF
cfg.resolution = 600;                    % 画像の細かさ [dpi]
cfg.resultFolder = "results";
cfg.fileName     = "fig1";

%% データ1：モーターの回転の速さと電流（9本目と同じ式。電圧を3通りに）
R = 1; L = 0.05; K = 0.1; J = 0.01; b = 0.01;
voltages = [10 7 4];
time = linspace(0, 3, 301)';
speed   = zeros(numel(time), numel(voltages));
current = zeros(numel(time), numel(voltages));
for k = 1:numel(voltages)
    Vs = voltages(k);
    f = @(t, x) [(Vs - R*x(1) - K*x(2))/L; (K*x(1) - b*x(2))/J];
    [~, X] = ode45(f, time, [0; 0], odeset(RelTol=1e-6));
    current(:, k) = X(:, 1);
    speed(:, k)   = X(:, 2);
end

%% データ2：電圧を変えて、回転の速さを3回ずつ測った例（動画と同じ数）
V = (2:2:10)';
W = [9.2 10.9 10.1; 18.7 21.4 20.0; 28.6 31.8 29.9; 38.2 42.1 40.3; 47.9 52.6 50.1];
m = mean(W, 2);
s = std(W, 0, 2);

%% データ3：コンデンサーの放電の電圧（動画と同じ式）
tD = 0:0.25:3;
v = 10*exp(-2*tD);

%% 図
fig = newPaperFigure(style);
layout = tiledlayout(fig, 2, 2, TileSpacing="compact", Padding="compact");

ax(1) = nexttile(layout);
for k = 1:numel(voltages)
    paperPlot(ax(1), time, speed(:, k), k, style, Name=voltages(k) + " V");
end
xlabel(ax(1), "時間 [s]")
ylabel(ax(1), "回転の速さ [rad/s]")
legend(ax(1), Location="southeast", Box="off")

ax(2) = nexttile(layout);
for k = 1:numel(voltages)
    paperPlot(ax(2), time, current(:, k), k, style, Name=voltages(k) + " V");
end
xlabel(ax(2), "時間 [s]")
ylabel(ax(2), "電流 [A]")
legend(ax(2), Location="northeast", Box="off")

ax(3) = nexttile(layout);
errorbar(ax(3), V, m, s, "o", Color=style.colors(1, :), MarkerFaceColor=style.colors(1, :), ...
    MarkerSize=2.5, LineWidth=style.LineWidth, CapSize=4)     % 印が大きいと、短い棒がかくれる
xlabel(ax(3), "電圧 [V]")
ylabel(ax(3), "回転の速さ [rad/s]")
xlim(ax(3), [0 12])
ylim(ax(3), [0 60])

ax(4) = nexttile(layout);
paperPlot(ax(4), tD, v, 1, style, Points=numel(tD));
ax(4).YScale = "log";                    % 縦の軸だけ対数（semilogy と同じ）
xlabel(ax(4), "時間 [s]")
ylabel(ax(4), "電圧 [V]")

addPanelLabels(ax)
fontsize(fig, style.FontSize, "points")  % 小さい図では、MATLAB が字を少し小さくするので、最後にそろえる

%% 保存して、大きさを確かめる
if ~isfolder(cfg.resultFolder)
    mkdir(cfg.resultFolder)
end
report = exportPaperFigure(fig, fullfile(cfg.resultFolder, cfg.fileName), ...
    Formats=cfg.formats, Resolution=cfg.resolution);
disp(report)

% 白黒で印刷したときに、線が見分けられるかを見るための画像
gray = im2gray(imread(fullfile(cfg.resultFolder, cfg.fileName + ".png")));
imwrite(gray, fullfile(cfg.resultFolder, cfg.fileName + "_gray.png"))
fprintf("図の説明の例：(c) 平均 ± 標準偏差、各電圧で %d 回測定。\n", size(W, 2))
