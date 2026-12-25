function fig = plotMotorRuns(run, runs, names, exact)
%PLOTMOTORRUNS 電流（上）、慣性モーメントを変えた速さ（中）、式の答えとのずれ（下）を描く
%   run は基準の条件、runs はくらべる条件の結果（どちらも simulateMotor の答え）。
%
% ずんだもんmatlab研究室 9本目「微分方程式を ode45 で解く」（説明用の例）
arguments
    run (1,1) struct
    runs (:,1) cell
    names (1,:) string
    exact table
end

fig = figure(Units="centimeters", Position=[2 2 14 17], Color="w");
layout = tiledlayout(fig, 3, 1, TileSpacing="compact", Padding="compact");
colors = lines(max(3, numel(runs)));
styles = ["-" "--" "-."];

ax(1) = nexttile(layout);
plot(ax(1), run.data.t, run.data.i, "-", Color=colors(1, :), LineWidth=1.4)
hold(ax(1), "on")
plot(ax(1), run.peak.t, run.peak.i, "o", Color=colors(1, :), MarkerFaceColor="w", LineWidth=1.2)
text(ax(1), run.peak.t, run.peak.i, sprintf("  最大 %.2f A（%.3f 秒）", run.peak.i, run.peak.t), VerticalAlignment="bottom")
ylim(ax(1), [0 1.25*run.peak.i])
ylabel(ax(1), "電流 [A]")

ax(2) = nexttile(layout);
hold(ax(2), "on")
for k = 1:numel(runs)
    D = runs{k}.data;
    plot(ax(2), D.t, D.w, styles(mod(k-1, 3)+1), Color=colors(k, :), LineWidth=1.4, DisplayName=names(k))
end
legend(ax(2), Location="southeast", Box="off")
ylabel(ax(2), "回転の速さ [rad/s]")
ylim(ax(2), [0 1.1*max(run.data.w)])

ax(3) = nexttile(layout);
step = 1:4:height(run.data);                 % ソルバーが進めた点だけ（間の3点は補間した値）
plot(ax(3), run.data.t(step), run.data.w(step) - exact.w(step), ".-", Color=colors(1, :), LineWidth=1)
yline(ax(3), 0, "-", Color=[0.4 0.4 0.4])
ylabel(ax(3), "式とのずれ [rad/s]")
xlabel(ax(3), "時間 [s]")

linkaxes(ax, "x")
grid(ax, "on")
box(ax, "on")
set(ax, FontSize=10)
end
