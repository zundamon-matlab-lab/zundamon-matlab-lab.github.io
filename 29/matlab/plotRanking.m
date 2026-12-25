function fig = plotRanking(R, column, se, options)
%PLOTRANKING 順位の表を、上から 1 位の順に横の点と幅で描く
%   R は rankSamples の結果、column は並べた列、se は R と同じ順の標準誤差（なければ NaN）。
%   棒ではなく点にしてある（棒は 0 から描かないと、差が大きく見えてしまうため）。
%
% ずんだもんmatlab研究室 29本目「sort で並べ替える」（説明用の例）
arguments
    R table {mustBeNonempty}
    column (1,1) string
    se (:,1) double
    options.Top (1,1) double {mustBePositive} = Inf
    options.Label (1,1) string = column
    options.LabelColumn (1,1) string = "name"
end

shown = find(~isnan(R.rank));                       % 欠けた行は描かない
shown = shown(1:min(options.Top, numel(shown)));
n = numel(shown);
fig = figure(Units="centimeters", Position=[2 2 13 max(5, 1.6 + 0.75*n)], Color="w");
ax = axes(fig);
errorbar(ax, R.(column)(shown), 1:n, 2*se(shown), "horizontal", "o", ...
    Color=[0 0.45 0.74], MarkerFaceColor=[0 0.45 0.74], LineWidth=1.3, CapSize=6)
ax.YDir = "reverse";                                % 1 位を上にする
ylim(ax, [0.4 n+0.6])
yticks(ax, 1:n)
yticklabels(ax, R.rank(shown) + "位  " + string(R.(options.LabelColumn)(shown)))
ax.TickLabelInterpreter = "none";
xlabel(ax, options.Label)
if any(~isnan(se(shown)))
    title(ax, "点：平均、線：平均 ± 2×標準誤差", FontWeight="normal")
end
grid(ax, "on")
box(ax, "on")
end
