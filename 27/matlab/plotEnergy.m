function fig = plotEnergy(curves, spacing)
%PLOTENERGY 時間とともにたまるエネルギー（左）と、測る間隔とずれ（右）を描く
%   curves は tau・time・energy・t95・total をもつ構造体の配列、
%   spacing は dt・actualError・gridError の列をもつ表（どちらも main.m が作る）。
%
% ずんだもんmatlab研究室 27本目「式を integral で積分する」（説明用の例）
arguments
    curves struct {mustBeNonempty}
    spacing table
end

fig = figure(Units="centimeters", Position=[2 2 18 8], Color="w");
layout = tiledlayout(fig, 1, 2, TileSpacing="compact", Padding="compact");

ax = nexttile(layout);
hold(ax, "on")
colors = lines(numel(curves));
styles = ["-" "--" "-." ":"];
for k = 1:numel(curves)
    c = curves(k);
    plot(ax, c.time, c.energy, styles(mod(k-1, 4) + 1), Color=colors(k, :), LineWidth=1.4, ...
        DisplayName="時定数 " + c.tau + " 秒")
    plot(ax, c.t95, 0.95*c.total, "o", Color=colors(k, :), MarkerFaceColor="w", LineWidth=1.4, HandleVisibility="off")
end
hold(ax, "off")
xlabel(ax, "時間 [s]")
ylabel(ax, "たまったエネルギー [J]")
title(ax, "丸：全部の 95% に届く時刻", FontWeight="normal")
legend(ax, Location="southeast", Box="off")
grid(ax, "on")
box(ax, "on")

ax = nexttile(layout);
loglog(ax, spacing.dt, spacing.actualError, "o-", spacing.dt, spacing.gridError, "s--", ...
    MarkerFaceColor="w", LineWidth=1.4)
xlabel(ax, "測る間隔 [s]")
ylabel(ax, "ずれ [J]")
title(ax, "測ったデータの積分（trapz）", FontWeight="normal")
legend(ax, ["本当のずれ" "データだけから出しためやす"], Location="southeast", Box="off")
grid(ax, "on")
end
