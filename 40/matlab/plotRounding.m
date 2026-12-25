function fig = plotRounding(x, cancelError, n, sumError)
%PLOTROUNDING 桁落ち（左）と、足し算をくり返したときのずれ（右）を描く
%   x, cancelError   1 - cos(x) を、そのまま計算したときの割合のずれ
%   n, sumError      0.1 を足した回数と、ずれ（列ごとに計算のしかたが違う）
%
% ずんだもんmatlab研究室 40本目「小数の計算のずれ」（説明用の例）
arguments
    x (:,1) double
    cancelError (:,1) double
    n (:,1) double
    sumError (:,2) double
end

blue = [0.10 0.35 0.70];
red = [0.80 0.30 0.10];
fig = figure(Units="centimeters", Position=[2 2 17 8], Color="w");
layout = tiledlayout(fig, 1, 2, TileSpacing="compact", Padding="compact");
left = nexttile(layout);
loglog(left, x, max(cancelError, eps), ".", Color=red, MarkerSize=7)
yline(left, 1, "--", "全部のけたが消えた", Color=[0.4 0.4 0.4], LabelHorizontalAlignment="left")
xlabel(left, "x")
ylabel(left, "割合のずれ")
title(left, "1 - cos(x) をそのまま計算", FontWeight="normal")

right = nexttile(layout);
loglog(right, n, max(sumError(:, 1), 1e-17), "-", Color=red, LineWidth=1.3, DisplayName="ただ足し続ける")
hold(right, "on")
loglog(right, n, max(sumError(:, 2), 1e-17), "o", Color=blue, MarkerFaceColor="w", MarkerSize=4, ...
    LineWidth=1.1, DisplayName="compensatedSum")
xlabel(right, "0.1 を足した回数")
ylabel(right, "ずれ（0 は 1e-17 に描く）")
title(right, "足し算のくり返し", FontWeight="normal")
legend(right, Location="northwest", Box="off")
ylim(left, [1e-17 100])
xlim(left, [min(x)/2 2*max(x)])
left.XTick = 10.^(-15:3:15);                  % 3 けたごとに目盛り
ylim(right, [1e-18 1e-3])
xlim(right, [min(n)/2 2*max(n)])
right.XTick = 10.^(0:9);
for ax = [left right]
    set(ax, FontSize=10, XMinorGrid="off", YMinorGrid="off")
    grid(ax, "on")
end
end
