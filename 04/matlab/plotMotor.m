function fig = plotMotor(runs, curves, inertia, p)
%PLOTMOTOR J を変えたときの速さ（上）と、計算のしかたごとのずれ（下）を描く
%   runs は {名前, 時刻, 速さ} を縦に並べたセル配列、curves は runMotorModel の表のセル配列（main.m が作る）。
%
% ずんだもんmatlab研究室 4本目「Simulinkってなに？」（説明用の例）
arguments
    runs (:,3) cell
    curves (:,1) cell
    inertia (1,:) double
    p (1,1) struct
end

fig = figure(Units="centimeters", Position=[2 2 14 15], Color="w");
layout = tiledlayout(fig, 2, 1, TileSpacing="compact", Padding="compact");
colors = lines(max(numel(curves), height(runs)));

top = nexttile(layout);
hold(top, "on")
marks = gobjects(numel(curves), 1);
for k = 1:numel(curves)
    pk = p;
    pk.J = inertia(k);
    x = linspace(0, curves{k}.t(end), 400);
    plot(top, x, motorExact(pk, x), "-", Color=colors(k, :), LineWidth=1.2)
    marks(k) = plot(top, curves{k}.t, curves{k}.w, "o", Color=colors(k, :), MarkerFaceColor="w", MarkerSize=5);
end
legend(top, marks, "J = " + inertia + " kg·m²", Location="southeast", Box="off")
ylabel(top, "回転の速さ [rad/s]")
ylim(top, [0 1.08*p.T/p.b])
title(top, "丸：Simulink、線：手で解いた式", FontWeight="normal")

bottom = nexttile(layout);
styles = ["-" "--" "-" ":"];
widths = [1.2 3 1.2 1.6];
for k = 1:height(runs)
    gap = abs(runs{k, 3} - motorExact(p, runs{k, 2}));
    gap(gap == 0) = NaN;                       % 対数の軸では 0 を描けない
    semilogy(bottom, runs{k, 2}, gap, styles(mod(k-1, 4)+1), Color=colors(k, :), LineWidth=widths(mod(k-1, 4)+1))
    hold(bottom, "on")
end
legend(bottom, string(runs(:, 1)), Location="southoutside", NumColumns=2, Box="off")
xlabel(bottom, "時間 [s]")
ylabel(bottom, "式とのずれ [rad/s]")
ylim(bottom, [1e-10 10])
title(bottom, "計算のしかたごとの、手で解いた式とのずれ", FontWeight="normal")

linkaxes([top bottom], "x")
grid([top bottom], "on")
box([top bottom], "on")
set([top bottom], FontSize=10)
end
