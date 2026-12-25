function fig = plotSpringStudy(D, est, runs, R)
%PLOTSPRINGSTUDY 測った揺れ・ダンパーの比べ・揺らす速さと振れ幅・遅れの 4 枚を描く
%   D 測ったデータ（time_s・position_mm）、est estimateDamping の戻り値、
%   runs 名前（name）と計算（data）をもつ構造体の配列、R harmonicResponse の戻り値
%
% ずんだもんmatlab研究室 25本目「ばねの振動を ode45 で解く」（説明用の例）
arguments
    D table
    est (1,1) struct
    runs struct {mustBeNonempty}
    R table
end

fig = figure(Units="centimeters", Position=[2 2 18 13], Color="w");
layout = tiledlayout(fig, 2, 2, TileSpacing="compact", Padding="compact");
ax = gobjects(4, 1);
for k = 1:4
    ax(k) = nexttile(layout);
end
hold(ax, "on")

plot(ax(1), D.time_s, D.position_mm, ".", Color=[0.6 0.6 0.6])
s = linspace(D.time_s(1), D.time_s(end), 1000);
plot(ax(1), s, est.model(s), "-", LineWidth=1.2)
xlabel(ax(1), "時刻 [s]")
ylabel(ax(1), "位置 [mm]")
legend(ax(1), ["測った値" "当てはめた式"], Box="off")

styles = ["-" "--" "-." ":"];
for k = 1:numel(runs)
    S = runs(k).data;
    plot(ax(2), S.time, S.position*1e3, styles(mod(k-1, 4) + 1), LineWidth=1.4)
end
xlabel(ax(2), "時刻 [s]")
ylabel(ax(2), "位置 [mm]")
legend(ax(2), [runs.name], Box="off")

plot(ax(3), R.omega, R.amplitudeExact*1e3, "-", R.omega, R.amplitude*1e3, "o", LineWidth=1.2)
xlabel(ax(3), "揺らす速さ [rad/s]")
ylabel(ax(3), "振れ幅 [mm]")
legend(ax(3), ["手で解いた式" "ode45"], Box="off")

plot(ax(4), R.omega, R.lagExact, "-", R.omega, R.lag, "o", LineWidth=1.2)
yline(ax(4), 90, ":")
xlabel(ax(4), "揺らす速さ [rad/s]")
ylabel(ax(4), "力からの遅れ [度]")
ylim(ax(4), [0 180])
yticks(ax(4), 0:45:180)

grid(ax, "on")
box(ax, "on")
end
