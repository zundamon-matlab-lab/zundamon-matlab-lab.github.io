function fig = plotHeat(R, exact, times, study, longest)
%PLOTHEAT 温度の分布（左）・色の図（中）・時間の刻みとずれ（右）を描く
%   R は solveHeat の戻り値、exact は times [s] での手で解いた温度（列が時刻）。
%   study は timeStep・implicit・crankNicolson・noSoftStart の列をもつ表（main.m が作る）。
%   longest は、陽解法で使えるいちばん長い刻み [s]。
%
% ずんだもんmatlab研究室 38本目「熱の伝わり方を差分法で」（説明用の例）
arguments
    R (1,1) struct
    exact double
    times (1,:) double
    study table
    longest (1,1) double
end

fig = figure(Units="centimeters", Position=[2 2 24 9], Color="w");
layout = tiledlayout(fig, 1, 3, TileSpacing="compact", Padding="compact");
cm = R.x*100;

ax = nexttile(layout);
hold(ax, "on")
colors = lines(numel(times));
for k = 1:numel(times)
    [~, j] = min(abs(R.t - times(k)));
    plot(ax, cm, exact(:, k), "-", Color=colors(k, :), LineWidth=1.2, DisplayName=times(k) + " 秒")
    plot(ax, cm, R.T(:, j), "o", Color=colors(k, :), MarkerSize=4, HandleVisibility="off")
end
hold(ax, "off")
xlabel(ax, "場所 [cm]")
ylabel(ax, "温度 [℃]")
title(ax, "点：差分法、線：手で解いた式", FontWeight="normal")
legend(ax, Location="southoutside", NumColumns=2, Box="off")
grid(ax, "on")
box(ax, "on")

ax = nexttile(layout);
imagesc(ax, cm, R.t, R.T')
axis(ax, "xy")
bar_ = colorbar(ax);
bar_.Label.String = "温度 [℃]";
xlabel(ax, "場所 [cm]")
ylabel(ax, "時間 [s]")

ax = nexttile(layout);
loglog(ax, study.timeStep, study.implicit, "o-", study.timeStep, study.crankNicolson, "s-", ...
    study.timeStep, study.noSoftStart, "x--", MarkerFaceColor="w", LineWidth=1.3)
xline(ax, longest, ":", "陽解法の上限", LabelHorizontalAlignment="right", HandleVisibility="off")
xlim(ax, [longest/2, 2*max(study.timeStep)])
xlabel(ax, "時間の刻み [s]")
ylabel(ax, "いちばん大きいずれ [℃]")
legend(ax, ["陰解法" "中間の方法" "中間（始め方の工夫なし）"], Location="southoutside", Box="off")
grid(ax, "on")
end
