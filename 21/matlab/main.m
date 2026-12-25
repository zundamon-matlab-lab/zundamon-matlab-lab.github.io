%% ばらばらの場所で測った温度から、面・最大の場所・熱い範囲の面積・断面を求める（MATLAB 用・本格版。説明用の例）
% ずんだもんmatlab研究室 21本目「2次元のデータをグラフに」
%
% 動画では、格子の上の温度を式で計算した。実験では、測れた場所がばらばらのことが多い。
%   1. 測った点（x・y・温度）から、格子の上の温度を見積もる
%   2. 1 点ずつ隠して見積もり、その面がどれくらい信用できるかを確かめる
%   3. 最大の場所と、しきい値より熱い範囲の面積を求める
%   4. 好きな 2 点を結ぶ線にそった断面を取り出す
%
% 使い方：このフォルダーを現在のフォルダーにして main と打つ。
%         自分のデータで使うときは、下の「設定」を書きかえる。
% 必要なもの：MATLAB R2021a 以降。追加のツールボックスは使わない。

clearvars
close all

%% 設定（説明用の例：横 1 m・縦 0.6 m の板を、70 か所で測った）
cfg.file      = "plate_points.csv";     % x [m]・y [m]・値 の列をもつ CSV
cfg.xName     = "x";
cfg.yName     = "y";
cfg.valueName = "temp";
cfg.xGrid     = 0:0.01:1;               % 面を計算する格子 [m]
cfg.yGrid     = 0:0.01:0.6;
cfg.method    = "natural";              % つなぎ方："natural"（なめらか）か "linear"（三角形の平面）
cfg.threshold = 50;                     % この温度以上の範囲の面積を求める [℃]
cfg.lineFrom  = [0 0.3];                % 断面の線の始まりと終わり [m]
cfg.lineTo    = [1 0.3];
cfg.resultFolder = "results";

%% 1. 読んで、格子の上の値を見積もる
D = rmmissing(readtable(cfg.file));
x = D.(cfg.xName);
y = D.(cfg.yName);
v = D.(cfg.valueName);
[X, Y, V] = gridScattered(x, y, v, cfg.xGrid, cfg.yGrid, Method=cfg.method);
fprintf("%d か所の測定から、%d × %d の格子の値を見積もりました（測った点の外側で NaN なのは %d 点）。\n", ...
    numel(v), height(V), width(V), nnz(isnan(V)))

%% 2. 1 点ずつ隠して、まわりの点だけから見積もってみる
e = leaveOneOut(x, y, v, Method=cfg.method);
[worst, at] = max(abs(e));
fprintf("隠した点とのずれ：半分の点で %.2f ℃ 以下、最大は (%.2f, %.2f) の %.1f ℃（%d 点で確かめた）\n", ...
    median(abs(e), "omitnan"), x(at), y(at), worst, nnz(~isnan(e)))

%% 3. 最大の場所と、熱い範囲の面積
[Vmax, i] = max(V(:));
[measuredMax, j] = max(v);
A = areaAbove(X, Y, V, cfg.threshold);
fprintf("面の最大：%.1f ℃（x = %.2f、y = %.2f）　測った点の最大：%.1f ℃（x = %.2f、y = %.2f）\n", ...
    Vmax, X(i), Y(i), measuredMax, x(j), y(j))
fprintf("%g ℃ 以上の面積：%.4f m^2（値のわかる範囲 %.3f m^2 の %.1f %%）\n", ...
    cfg.threshold, A.area, A.known, 100*A.fraction)

%% 4. 断面
[distance, along] = sliceField(X, Y, V, cfg.lineFrom, cfg.lineTo);

%% 図と表を残す
fig = plotField(X, Y, V, [x y], cfg.threshold, distance, along, [cfg.lineFrom; cfg.lineTo]);
if ~isfolder(cfg.resultFolder)
    mkdir(cfg.resultFolder)
end
exportgraphics(fig, fullfile(cfg.resultFolder, "plate.pdf"), ContentType="vector")
exportgraphics(fig, fullfile(cfg.resultFolder, "plate.png"), Resolution=300)
writetable(table(distance, along, VariableNames=["distance_m" "temp_degC"]), ...
    fullfile(cfg.resultFolder, "slice.csv"))
writetable(table(x, y, v, e, VariableNames=["x_m" "y_m" "temp_degC" "leaveOneOutError"]), ...
    fullfile(cfg.resultFolder, "points_checked.csv"))
fprintf("図と表を %s に保存しました。\n", cfg.resultFolder)
