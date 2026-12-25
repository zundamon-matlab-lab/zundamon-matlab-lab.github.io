function fig = plotCalibration(cal, signal, signalText, valueText)
%PLOTCALIBRATION 校正表・読みかえた点（上）と、つなぎ方のちがい（下）を描く
%   下のグラフは、直線でつないだ値からの差。表の点の上では、どの方法も 0 になる。
%
% ずんだもんmatlab研究室 23本目「表の間の値を補間で求める」（説明用の例）
arguments
    cal (1,1) Calibration
    signal (:,1) double
    signalText (1,1) string = "信号"
    valueText (1,1) string = "値"
end

[value, u, inside] = cal.read(signal);
g = linspace(cal.Signal(1), cal.Signal(end), 400)';
straight = interp1(cal.Signal, cal.Value, g);
fig = figure(Units="centimeters", Position=[2 2 14 14], Color="w");
layout = tiledlayout(fig, 3, 1, TileSpacing="compact", Padding="compact");
top = nexttile(layout, [2 1]);
bottom = nexttile(layout);
hold([top bottom], "on")

plot(top, g, cal.read(g), "-", Color=[0.10 0.35 0.70], LineWidth=1.3, DisplayName="つなぎ方：" + cal.Method)
plot(top, cal.Signal, cal.Value, "s", Color=[0.10 0.35 0.70], MarkerFaceColor=[0.10 0.35 0.70], ...
    DisplayName="校正表の点")
errorbar(top, signal(inside), value(inside), u(inside), "o", Color=[0.80 0.30 0.10], ...
    MarkerFaceColor="w", LineWidth=1.3, DisplayName="読みかえた値（± 標準偏差）")
if any(~inside)
    xline(top, signal(~inside), ":", "表の外", Color=[0.4 0.4 0.4], LabelVerticalAlignment="bottom", ...
        LabelHorizontalAlignment="left", HandleVisibility="off")
end
legend(top, Location="northwest", Box="off")

plot(bottom, g, interp1(cal.Signal, cal.Value, g, "pchip") - straight, "-", Color=[0.10 0.35 0.70], ...
    LineWidth=1.3, DisplayName="pchip")
if numel(cal.Signal) >= 4
    plot(bottom, g, interp1(cal.Signal, cal.Value, g, "spline") - straight, "--", ...
        Color=[0.10 0.55 0.35], LineWidth=1.3, DisplayName="spline")
end
yline(bottom, 0, "-", Color=[0.4 0.4 0.4], HandleVisibility="off")
legend(bottom, Location="northeast", Orientation="horizontal", Box="off")
ylabel(top, valueText)
ylabel(bottom, "直線との差")
xlabel(bottom, signalText)
linkaxes([top bottom], "x")
every = [cal.Signal(:); signal(:)];
xlim(top, [min(every) max(every)] + 0.04*(max(every) - min(every))*[-1 1])   % 端の点が枠にかからないように
ylim(top, [min(cal.Value) max(cal.Value)] + 0.05*(max(cal.Value) - min(cal.Value))*[-1 1])
ylim(bottom, ylim(bottom).*[1 1.3])
for ax = [top bottom]
    set(ax, FontSize=10, Layer="top", Box="on")
    grid(ax, "on")
end
top.XTickLabel = [];
end
