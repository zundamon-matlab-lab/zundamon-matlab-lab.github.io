function fig = plotCooling(curves, threshold)
%PLOTCOOLING 測った温度と当てはめた式（上）、そのずれ（下）を描く
%   curves は、name・data・fit をもつ構造体の配列（main.m が作る）。
%
% ずんだもんmatlab研究室 8本目「ファイルをまとめて処理」（説明用の例）
arguments
    curves struct {mustBeNonempty}
    threshold (1,1) double
end

fig = figure(Units="centimeters", Position=[2 2 14 14], Color="w");
layout = tiledlayout(fig, 3, 1, TileSpacing="compact", Padding="compact");
top = nexttile(layout, [2 1]);
bottom = nexttile(layout);
hold([top bottom], "on")
colors = lines(numel(curves));
shapes = ["o" "s" "^" "d" "v" "p" "h" "<" ">"];
points = gobjects(numel(curves), 1);

for k = 1:numel(curves)
    D = curves(k).data;
    x = linspace(D.time(1), D.time(end), 200);
    mark = shapes(mod(k-1, numel(shapes)) + 1);
    plot(top, x, curves(k).fit.model(x), "-", Color=colors(k, :), LineWidth=1.2)
    points(k) = plot(top, D.time, D.temp, mark, Color=colors(k, :), MarkerFaceColor="w", LineWidth=1.2);
    plot(bottom, D.time, D.temp - curves(k).fit.model(D.time), "-" + mark, ...
        Color=colors(k, :), MarkerFaceColor="w", LineWidth=1)
end

yline(top, threshold, "--", threshold + " ℃", Color=[0.4 0.4 0.4])
yline(bottom, 0, "-", Color=[0.4 0.4 0.4])
legend(top, points, [curves.name], Interpreter="none", Location="northeast", Box="off")
ylabel(top, "温度 [℃]")
ylabel(bottom, "ずれ [℃]")
xlabel(bottom, "時間 [分]")
title(top, "点：測った値、線：当てはめた式", FontWeight="normal")
linkaxes([top bottom], "x")
grid([top bottom], "on")
box([top bottom], "on")
set([top bottom], FontSize=10)
top.XTickLabel = [];
end
