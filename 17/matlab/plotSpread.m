function fig = plotSpread(x, S, step, xText)
%PLOTSPREAD 測った順の点・ヒストグラム・正規分布との比べ方を 1 枚に描く
%   上：測った順。だんだん上がる・下がるような流れがないかを見る
%       （流れがあると、標準誤差や信頼区間はそのままでは使えない）
%   左下：ヒストグラムと、同じ平均・標準偏差の正規分布
%   右下：正規確率プロット。点が直線に近ければ、正規分布に近い
%
% ずんだもんmatlab研究室 17本目「測った値のばらつき」（説明用の例）
arguments
    x (:,1) double
    S (1,:) table
    step (1,1) double {mustBePositive}
    xText (1,1) string = "測った値"
end

x = x(~isnan(x));
n = numel(x);
limits = [min(x) max(x)] + max(0.1*(max(x) - min(x)), step/2)*[-1 1];   % 端の点が枠にかからないように
blue = [0.10 0.35 0.70];
red = [0.80 0.30 0.10];
fig = figure(Units="centimeters", Position=[2 2 16 13], Color="w");
layout = tiledlayout(fig, 2, 2, TileSpacing="compact", Padding="compact");

ax1 = nexttile(layout, [1 2]);
hold(ax1, "on")
band = [0.5 n+0.5 n+0.5 0.5];
h(1) = fill(ax1, band, S.mean + S.std*[-1 -1 1 1], [0.90 0.94 0.99], EdgeColor="none", ...
    DisplayName="平均 ± 標準偏差");
h(2) = fill(ax1, band, [S.meanLow S.meanLow S.meanHigh S.meanHigh], [0.66 0.79 0.95], ...
    EdgeColor="none", DisplayName="平均の信頼区間");
yline(ax1, S.mean, "-", Color=blue, LineWidth=1)
h(3) = plot(ax1, 1:n, x, "o", Color=red, MarkerFaceColor="w", LineWidth=1.3, DisplayName="測った値");
legend(ax1, h([3 1 2]), Location="northoutside", Orientation="horizontal", Box="off")
xlim(ax1, [0.5 n+0.5])
ylim(ax1, limits)
xlabel(ax1, "測った順")
ylabel(ax1, xText)

ax2 = nexttile(layout);
hold(ax2, "on")
edges = (min(x) - step/2):step:(max(x) + step);
histogram(ax2, x, edges, FaceColor=[0.66 0.79 0.95], EdgeColor=blue)
g = linspace(S.mean - 3.5*S.std, S.mean + 3.5*S.std, 200);
plot(ax2, g, n*step*exp(-((g - S.mean)/S.std).^2/2)/(S.std*sqrt(2*pi)), "-", Color=red, LineWidth=1.3)
xlabel(ax2, xText)
ylabel(ax2, "回数")
xlim(ax2, [min(g(1), edges(1)) max(g(end), edges(end))])

ax3 = nexttile(layout);
hold(ax3, "on")
expected = sqrt(2)*erfinv(2*((1:n)' - 0.5)/n - 1);   % 正規分布なら、このくらいの所に来るはずの値
plot(ax3, expected, S.mean + S.std*expected, "-", Color=blue, LineWidth=1)
plot(ax3, expected, sort(x), "o", Color=red, MarkerFaceColor="w", LineWidth=1.3)
xlabel(ax3, "正規分布なら来る所（σ の倍数）")
ylabel(ax3, xText)
xlim(ax3, 1.15*expected(end)*[-1 1])
ylim(ax3, limits)

for ax = [ax1 ax2 ax3]
    set(ax, FontSize=10, Layer="top", Box="on")
    grid(ax, "on")
end
end
