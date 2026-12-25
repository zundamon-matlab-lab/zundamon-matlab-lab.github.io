function [X, Y, V] = gridScattered(x, y, v, xGrid, yGrid, options)
%GRIDSCATTERED ばらばらの点で測った値から、格子の上の値を見積もる
%   [X, Y, V] = gridScattered(x, y, v, xGrid, yGrid) は、meshgrid と同じ形の行列を返す
%   （行が y、列が x）。そのまま surf や contour に渡せる。
%   Method は "natural"（なめらか。既定）か "linear"（3 点ずつの三角形の平面でつなぐ）。
%
%   測った点を囲む範囲の外は、見積もる手がかりがないので NaN にする。
%   同じ場所の測定が 2 回以上あるときは、平均して 1 点にする（警告を出す）。
%   x と y は同じ単位にする（点どうしの近さを使って計算するため）。
%
% ずんだもんmatlab研究室 21本目「2次元のデータをグラフに」（説明用の例）
arguments
    x (:,1) double {mustBeFinite}
    y (:,1) double {mustBeFinite}
    v (:,1) double {mustBeFinite}
    xGrid (1,:) double {mustBeFinite}
    yGrid (1,:) double {mustBeFinite}
    options.Method (1,1) string {mustBeMember(options.Method, ["natural" "linear"])} = "natural"
end
if numel(x) ~= numel(y) || numel(x) ~= numel(v)
    error("gridScattered:sizeMismatch", "x・y・値の数をそろえてください（%d・%d・%d）。", ...
        numel(x), numel(y), numel(v))
end
[P, ~, k] = unique([x y], "rows");
if height(P) < numel(v)
    warning("gridScattered:repeatedPoint", "同じ場所の測定を平均しました（%d 点 → %d 点）。", ...
        numel(v), height(P))
end
v = accumarray(k, v, [], @mean);
if rank(P - mean(P, 1)) < 2
    error("gridScattered:onOneLine", "点が 1 本の直線の上に並んでいるので、面を作れません。")
end
F = scatteredInterpolant(P(:, 1), P(:, 2), v, options.Method, "none");
[X, Y] = meshgrid(xGrid, yGrid);
V = F(X, Y);
end
