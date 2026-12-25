function fig = plotUncertainty(r, xText)
%PLOTUNCERTAINTY 結果のばらつきの形（左）と、どの測定が効いているか（右）を描く
%   左の線は、線形の近似から決まる正規分布。棒の形とずれていたら、近似では足りない。
%
% ずんだもんmatlab研究室 28本目「誤差の伝わり方を調べる」（説明用の例）
arguments
    r (1,1) struct
    xText (1,1) string = "計算の結果"
end

fig = figure(Units="centimeters", Position=[2 2 17 8.5], Color="w");
layout = tiledlayout(fig, 1, 5, TileSpacing="compact", Padding="compact");
left = nexttile(layout, [1 3]);
hold(left, "on")
histogram(left, r.samples, 80, Normalization="pdf", FaceColor=[0.66 0.79 0.95], ...
    EdgeColor="none", DisplayName="モンテカルロ法")
g = linspace(r.value - 4*r.std, r.value + 4*r.std, 300);
plot(left, g, exp(-((g - r.value)/r.std).^2/2)/(r.std*sqrt(2*pi)), "-", ...
    Color=[0.80 0.30 0.10], LineWidth=1.4, DisplayName="線形の近似")
xline(left, [r.mcLow r.mcHigh], "--", Color=[0.10 0.35 0.70], HandleVisibility="off")
xlim(left, [min(r.mcLow - r.mcStd, g(1)), max(r.mcHigh + r.mcStd, g(end))])
xlabel(left, xText)
ylabel(left, "確率密度")
title(left, "破線の間に " + 100*r.confidence + "%", FontWeight="normal")
legend(left, Location="northoutside", Orientation="horizontal", Box="off")

right = nexttile(layout, [1 2]);
names = string(r.budget.Properties.RowNames);
barh(right, categorical(names, flipud(names)), r.budget.share, 0.5, FaceColor=[0.10 0.35 0.70])
xlabel(right, "結果のばらつきに占める分 [%]")
xlim(right, [0 100])
for ax = [left right]
    set(ax, FontSize=10, Layer="top", Box="on")
    grid(ax, "on")
end
end
