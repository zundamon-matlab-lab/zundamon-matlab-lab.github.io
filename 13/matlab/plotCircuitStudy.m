function fig = plotCircuitStudy(result, S, options)
%PLOTCIRCUITSTUDY 部品ごとの電力（左）と、値を変えたときの電流（右）を描く
%   result は solveCircuit、S は sweepPart の戻り値。
%   Show に部品の名前を並べると、その部品の電流だけを描く。
%
% ずんだもんmatlab研究室 13本目「連立方程式を行列で解く」（説明用の例）
arguments
    result (1,1) struct
    S table
    options.Show (1,:) string = result.parts.name(result.parts.type == "R")'
    options.XLabel (1,1) string = "変えた値"
end

fig = figure(Units="centimeters", Position=[2 2 18 8], Color="w");
layout = tiledlayout(fig, 1, 2, TileSpacing="compact", Padding="compact");

ax = nexttile(layout);
P = result.parts;
bar(ax, categorical(P.name, P.name), P.power_W, FaceColor=[0.35 0.55 0.75])
yline(ax, 0, "-")
ylabel(ax, "電力 [W]")
title(ax, "正：使う、負：送り出す", FontWeight="normal")
grid(ax, "on")

ax = nexttile(layout);
styles = ["-" "--" "-." ":"];
hold(ax, "on")
for k = 1:numel(options.Show)
    plot(ax, S.value, S.("I_" + options.Show(k)), styles(mod(k-1, numel(styles)) + 1), LineWidth=1.6)
end
yline(ax, 0, "-", Color=[0.5 0.5 0.5], HandleVisibility="off")
hold(ax, "off")
xlabel(ax, options.XLabel)
ylabel(ax, "電流 [A]")
legend(ax, options.Show, Location="northwest", Box="off")
grid(ax, "on")
box(ax, "on")
end
