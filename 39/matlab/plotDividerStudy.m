function fig = plotDividerStudy(choices, spec, waves, D, fitted)
%PLOTDIVIDERSTUDY 分圧の候補・方形波への反応・時定数の当てはめを描く
%   choices は evaluateDivider の表、waves は period・time・voltage をもつ構造体の配列、
%   D は time_s・voltage_V の列をもつ表、fitted は fitTimeConstant の戻り値。
%
% ずんだもんmatlab研究室 39本目「分圧とRC回路」（説明用の例）
arguments
    choices table
    spec (1,1) struct
    waves struct {mustBeNonempty}
    D table
    fitted (1,1) struct
end

fig = figure(Units="centimeters", Position=[2 2 24 9], Color="w");
layout = tiledlayout(fig, 1, 3, TileSpacing="compact", Padding="compact");

ax = nexttile(layout);
k = (1:height(choices))';
errorbar(ax, k, choices.vout_V, choices.vout_V - choices.lowest_V, choices.highest_V - choices.vout_V, ...
    "o", MarkerFaceColor="w", LineWidth=1.3)
yline(ax, spec.limit, "--", "上限 " + spec.limit + " V", Color=[0.8 0.2 0.2], LabelHorizontalAlignment="left", FontSize=8)
xticks(ax, k)
xticklabels(ax, compose("%g k・%g k", choices.R1/1e3, choices.R2/1e3))
xtickangle(ax, 30)
xlim(ax, [0.5 numel(k)+0.5])
ylim(ax, [min(choices.lowest_V) spec.limit] + [-0.1 0.15])
ylabel(ax, "出力の電圧 [V]")
title(ax, "点：ふだん、棒：いちばん悪い条件まで", FontWeight="normal")
grid(ax, "on")

ax = nexttile(layout);
hold(ax, "on")
styles = ["-" "--" "-." ":"];
for i = 1:numel(waves)
    plot(ax, waves(i).time/waves(i).period, waves(i).voltage, styles(mod(i-1, 4) + 1), LineWidth=1.4, ...
        DisplayName="周期 " + waves(i).period + " 秒")
end
hold(ax, "off")
xlim(ax, [0 1])
xlabel(ax, "時間 ÷ 周期")
ylabel(ax, "コンデンサの電圧 [V]")
title(ax, "方形波を入れて、落ち着いたあとの 1 周期", FontWeight="normal")
legend(ax, Location="southoutside", NumColumns=3, Box="off")
grid(ax, "on")
box(ax, "on")

ax = nexttile(layout);
plot(ax, D.time_s, D.voltage_V, ".", D.time_s, fitted.model(D.time_s), "-", LineWidth=1.3, MarkerSize=9)
xlabel(ax, "時間 [s]")
ylabel(ax, "電圧 [V]")
title(ax, sprintf("時定数 %.4f ± %.4f 秒", fitted.tau, diff(fitted.tauInterval)/2), FontWeight="normal")
legend(ax, ["測った値" "当てはめた式"], Location="southeast", Box="off")
grid(ax, "on")
end
