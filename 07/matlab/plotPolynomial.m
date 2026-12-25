function fig = plotPolynomial(fit, x, y, xText, yText)
%PLOTPOLYNOMIAL 点・式・2 種類の区間（上）と、残差（下）を描く
%   残差は「測った値 − 式の値」。0 のまわりにばらばらに散っていればよい。
%   弓なりに並ぶときは、式の形（次数）が合っていない。
%
% ずんだもんmatlab研究室 7本目「近似直線と近似曲線」（説明用の例）
arguments
    fit (1,1) struct
    x (:,1) double
    y (:,1) double
    xText (1,1) string = "x"
    yText (1,1) string = "y"
end

G = predictPolynomial(fit, linspace(fit.xRange(1), fit.xRange(2), 200)');
fig = figure(Units="centimeters", Position=[2 2 14 14], Color="w");
layout = tiledlayout(fig, 3, 1, TileSpacing="compact", Padding="compact");
top = nexttile(layout, [2 1]);
bottom = nexttile(layout);
hold([top bottom], "on")

band = [G.x; flipud(G.x)];
percent = 100*fit.confidence + "%";
h(1) = fill(top, band, [G.newLow; flipud(G.newHigh)], [0.90 0.94 0.99], EdgeColor="none", ...
    DisplayName="次の 1 回が入る範囲（" + percent + "）");
h(2) = fill(top, band, [G.lineLow; flipud(G.lineHigh)], [0.66 0.79 0.95], EdgeColor="none", ...
    DisplayName="式そのものの範囲（" + percent + "）");
h(3) = plot(top, G.x, G.y, "-", Color=[0.10 0.35 0.70], LineWidth=1.3, ...
    DisplayName=fit.degree + " 次の式");
h(4) = plot(top, x, y, "o", Color=[0.80 0.30 0.10], MarkerFaceColor="w", LineWidth=1.3, ...
    DisplayName="測った値");
legend(top, h([4 3 2 1]), Location="best", Box="off")

residual = y - polyval(fit.p, x);
plot(bottom, x, residual, "o", Color=[0.80 0.30 0.10], MarkerFaceColor="w", LineWidth=1.3)
yline(bottom, 0, "-", Color=[0.4 0.4 0.4])
if any(residual)
    ylim(bottom, 1.2*max(abs(residual))*[-1 1])
end
ylabel(top, yText)
ylabel(bottom, "残差")
xlabel(bottom, xText)
linkaxes([top bottom], "x")
xlim(top, fit.xRange + 0.02*diff(fit.xRange)*[-1 1])   % 端の点が枠にかからないように
grid([top bottom], "on")
box([top bottom], "on")
set([top bottom], FontSize=10, Layer="top")
top.XTickLabel = [];
end
