function fig = plotDiodeStudy(cfg, bySupply, byResistance, byTemperature)
%PLOTDIODESTUDY 動作点の図（左上）と、電源・抵抗・温度を変えた結果を描く
%   表は main.m が作る。どれも 1 列目が変えた値で、V_V・I_mA の列をもつ。
%
% ずんだもんmatlab研究室 19本目「方程式を fzero で解く」（説明用の例）
arguments
    cfg (1,1) struct
    bySupply table
    byResistance table
    byTemperature table
end

fig = figure(Units="centimeters", Position=[2 2 17 13], Color="w");
layout = tiledlayout(fig, 2, 2, TileSpacing="compact", Padding="compact");

ax = nexttile(layout);
[V, I] = diodeOperatingPoint(cfg.supply, cfg.resistance, cfg.Is, cfg.Vt);
v = linspace(0, 1.15*V, 400);
plot(ax, v, (cfg.supply - v)/cfg.resistance*1e3, "--", ...
    v, cfg.Is*expm1(v/cfg.Vt)*1e3, "-", V, I*1e3, "o", LineWidth=1.4, MarkerFaceColor="w")
ylim(ax, [0 2*I*1e3])
xlabel(ax, "ダイオードの電圧 [V]")
ylabel(ax, "電流 [mA]")
legend(ax, ["抵抗の電流" "ダイオードの電流" "動作点"], Location="northwest", Box="off")

curve(nexttile(layout), bySupply, "電源の電圧 [V]");
ax = curve(nexttile(layout), byResistance, "抵抗 [Ω]");
ax.XScale = "log";
curve(nexttile(layout), byTemperature, "温度 [℃]");
grid(findobj(fig, Type="axes"), "on")
end

function ax = curve(ax, T, name)
plot(ax, T{:, 1}, T.V_V, "o-", MarkerFaceColor="w", LineWidth=1.4)
xlabel(ax, name)
ylabel(ax, "ダイオードの電圧 [V]")
end
