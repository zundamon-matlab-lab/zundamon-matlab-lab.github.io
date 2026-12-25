function fig = plotGaps(t, x, y, filled, C, tolerance)
%PLOTGAPS 測った点・埋めた点・残した欠け（上）と、欠けの長さとずれの関係（下）を描く
%   C は compareFillMethods の表。tolerance は、許すずれの線を引く高さ。
%
% ずんだもんmatlab研究室 15本目「測ったデータの欠け（NaN）の扱い」（説明用の例）
arguments
    t (:,1) double
    x (:,1) double
    y (:,1) double
    filled (:,1) logical
    C table
    tolerance (1,1) double
end
fig = figure(Units="centimeters", Position=[2 2 16 14], Color="w");
layout = tiledlayout(fig, 2, 1, TileSpacing="compact", Padding="compact");

ax = nexttile(layout);
hold(ax, "on")
plot(ax, t, x, ".-", Color=[0 0.35 0.65], DisplayName="測った値")
plot(ax, t(filled), y(filled), "o", Color=[0.85 0.33 0.1], MarkerSize=5, LineWidth=1, ...
    DisplayName="埋めた値（見積もり）")
left = gapReport(t, y);                          % 埋めずに残した欠け
yr = ylim(ax);
for k = 1:height(left)
    a = max([left.from(k) t(1)]);                % max と min は NaN を飛ばす
    b = min([left.to(k) t(end)]);
    gray = patch(ax, [a b b a], yr([1 1 2 2]), [0.6 0.6 0.6], FaceAlpha=0.3, EdgeColor="none", ...
        DisplayName="埋めずに残した欠け");
    if k > 1
        gray.HandleVisibility = "off";           % 凡例には 1 つだけ出す
    end
end
ylim(ax, yr)
xlim(ax, [t(1) t(end)])
xlabel(ax, "時間 [分]")
ylabel(ax, "温度 [℃]")
legend(ax, Location="southoutside", Orientation="horizontal", Box="off")
box(ax, "on")

ax = nexttile(layout);
hold(ax, "on")
marks = ["o" "^" "s"];
names = unique(C.method, "stable");
for k = 1:numel(names)
    R = C(C.method == names(k), :);
    plot(ax, R.gap, R.error95, "-" + marks(k), MarkerFaceColor="w", LineWidth=1.2, DisplayName=names(k))
end
yline(ax, tolerance, "--", "許すずれ", HandleVisibility="off", LabelVerticalAlignment="bottom")
xlabel(ax, "欠けの前後の間 [分]")
ylabel(ax, "95 % の点のずれ [℃]")
legend(ax, Location="northwest", Box="off")
grid(ax, "on")
box(ax, "on")
end
