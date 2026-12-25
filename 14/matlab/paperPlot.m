function h = paperPlot(ax, x, y, k, style, options)
%PAPERPLOT k 番目の色・線の種類・印を組にして、線を 1 本描く
%   paperPlot(ax, x, y, k, style, Name="10 V") は、続けて呼ぶと重ねて描く（hold on は不要）。
%   点がたくさんある線でも、印は Points 個くらいにまびく。印の位置は k ごとに少しずらす。
%
% ずんだもんmatlab研究室 14本目「論文・発表に使えるグラフ」（説明用の例）
arguments
    ax (1,1) matlab.graphics.axis.Axes
    x (:,1) double
    y (:,1) double
    k (1,1) double {mustBePositive, mustBeInteger}
    style (1,1) struct
    options.Name (1,1) string = ""
    options.Points (1,1) double {mustBePositive, mustBeInteger} = 8
end
pick = @(list) list(mod(k-1, numel(list)) + 1);
step = max(1, floor(numel(x)/options.Points));
start = min(numel(x), 1 + floor((mod(k-1, 3)/3)*step));
hold(ax, "on")
h = plot(ax, x, y, LineStyle=pick(style.lines), Marker=pick(style.markers), ...
    MarkerIndices=start:step:numel(x), MarkerFaceColor="w", MarkerSize=4, ...
    Color=style.colors(mod(k-1, height(style.colors)) + 1, :), ...
    LineWidth=style.LineWidth, DisplayName=options.Name);
end
