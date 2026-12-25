function fig = plotFitModel(fits, names, x, y, xText, yText)
%PLOTFITMODEL 点と当てはめた式（上）、残差（下）を描く
%   うすい帯は、最後の式の「曲線そのもの」の信頼区間。
%   残差が同じ符号で続く所は、式の形が合っていない目印。
%
% ずんだもんmatlab研究室 18本目「データに式を当てはめる」（説明用の例）
arguments
    fits (1,:) cell {mustBeNonempty}
    names (1,:) string
    x (:,1) double
    y (:,1) double
    xText (1,1) string = "x"
    yText (1,1) string = "y"
end

colors = [0.55 0.55 0.55; 0.10 0.35 0.70; 0.10 0.55 0.35; 0.55 0.25 0.65];
styles = ["--" "-" "-." ":"];
marks = ["s" "o" "^" "d"];
fig = figure(Units="centimeters", Position=[2 2 14 14], Color="w");
layout = tiledlayout(fig, 3, 1, TileSpacing="compact", Padding="compact");
top = nexttile(layout, [2 1]);
bottom = nexttile(layout);
hold([top bottom], "on")
g = linspace(min(x), max(x), 200)';

last = fits{end};
J = numericJacobian(last.model, last.p, g);
b = betaincinv(last.confidence, 1/2, last.df/2);
half = sqrt(last.df*b/(1 - b))*sqrt(sum((J*last.covariance).*J, 2));
fill(top, [g; flipud(g)], [last.curve(g) - half; flipud(last.curve(g) + half)], ...
    [0.84 0.90 0.98], EdgeColor="none", DisplayName="曲線の " + 100*last.confidence + "% 信頼区間")
for k = 1:numel(fits)
    i = mod(k - 1, 4) + 1;
    plot(top, g, fits{k}.curve(g), styles(i), Color=colors(i, :), LineWidth=1.4, DisplayName=names(k))
    plot(bottom, x, fits{k}.residual, ":" + marks(i), Color=colors(i, :), ...
        MarkerFaceColor="w", LineWidth=1.2)
end
plot(top, x, y, "o", Color=[0.80 0.30 0.10], MarkerFaceColor="w", LineWidth=1.4, DisplayName="測った値")
yline(bottom, 0, "-", Color=[0.4 0.4 0.4])

legend(top, Location="southeast", Box="off")
ylabel(top, yText)
ylabel(bottom, "残差")
xlabel(bottom, xText)
linkaxes([top bottom], "x")
for ax = [top bottom]
    set(ax, FontSize=10, Layer="top", Box="on")
    grid(ax, "on")
end
top.XTickLabel = [];
end
