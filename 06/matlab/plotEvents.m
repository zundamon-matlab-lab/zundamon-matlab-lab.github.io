function fig = plotEvents(t, y, level, E, options)
%PLOTEVENTS 測った値と、見つけた区間（色の帯）を重ねて描く
%   E は findEvents の表。帯の上の数字は E の行の番号、赤い点は区間の中でいちばん離れた値。
%
% ずんだもんmatlab研究室 6本目「条件でデータを探す」（説明用の例）
arguments
    t (:,1) double
    y (:,1) double
    level (1,1) double
    E table
    options.XLabel (1,1) string = ""
    options.YLabel (1,1) string = ""
end
fig = figure(Units="centimeters", Position=[2 2 16 9], Color="w");
ax = axes(fig);
hold(ax, "on")
curve = plot(ax, t, y, ".-", Color=[0 0.35 0.65], LineWidth=1, MarkerSize=8);
yr = ylim(ax);
yr(2) = yr(2) + 0.12*diff(yr);           % 番号を書く場所を上にあける
ylim(ax, yr)
for k = 1:height(E)
    x = [E.tStart(k) E.tEnd(k)];
    band = patch(ax, x([1 2 2 1]), yr([1 1 2 2]), [0.93 0.6 0.1], FaceAlpha=0.25, EdgeColor="none");
    uistack(band, "bottom")
    text(ax, mean(x), yr(2) - 0.05*diff(yr), string(k), HorizontalAlignment="center", FontSize=11)
end
if height(E) > 0
    plot(ax, E.tExtreme, E.extreme, "o", Color=[0.8 0.1 0.1], MarkerFaceColor=[0.8 0.1 0.1], MarkerSize=5)
end
yline(ax, level, "--", "しきい値 " + level, Color=[0.3 0.3 0.3], LabelHorizontalAlignment="left", ...
    LabelVerticalAlignment="bottom")
uistack(curve, "top")
xlim(ax, [t(1) t(end)])
xlabel(ax, options.XLabel, Interpreter="none")
ylabel(ax, options.YLabel, Interpreter="none")
box(ax, "on")
ax.Layer = "top";
ax.FontSize = 11;
end
