function fig = plotGroups(T, S, groups, value, options)
%PLOTGROUPS 平均の棒・誤差棒・1 回ずつの測定の点を重ねて描く
%   groups の 1 つ目を横軸、2 つ目を色分けにする（条件が 1 つなら色分けなし）。
%   点を重ねるのは、回数が少ないときに、平均と誤差棒だけでは散らばり方がわからないため。
%   ErrorBar は "ci"（信頼区間）・"sd"（標準偏差）・"se"（標準誤差）。何の棒かは図の題に出る。
%
% ずんだもんmatlab研究室 30本目「条件ごとに平均を出す」（説明用の例）
arguments
    T table
    S table
    groups (1,:) string
    value (1,1) string
    options.ErrorBar (1,1) string {mustBeMember(options.ErrorBar, ["ci" "sd" "se"])} = "ci"
    options.XLabel (1,1) string = groups(1)
    options.YLabel (1,1) string = value
end
if numel(groups) > 2
    error("plotGroups:tooManyGroups", "図にできる条件は 2 つまでです。3 つ目からは、条件をしぼった表を渡してください。")
end
names = struct(ci="信頼区間", sd="標準偏差", se="標準誤差");
switch options.ErrorBar
    case "ci"
        half = S.ciHigh - S.average;
    case "sd"
        half = S.sd;
    case "se"
        half = S.se;
end

xs = unique(S.(groups(1)));
series = "全部";
seriesOfS = repmat(series, height(S), 1);
seriesOfT = repmat(series, height(T), 1);
if numel(groups) == 2
    seriesOfS = string(S.(groups(2)));
    seriesOfT = string(T.(groups(2)));
    series = unique(seriesOfS, "stable");
end

fig = figure(Units="centimeters", Position=[2 2 14 10], Color="w");
ax = axes(fig);
hold(ax, "on")
m = numel(series);
width = 0.8/m;
colors = lines(m);
for j = 1:m
    shift = (j - (m+1)/2)*width;                     % 色分けの棒を横に並べる
    inS = seriesOfS == series(j);
    [~, at] = ismember(S.(groups(1))(inS), xs);
    bar(ax, at + shift, S.average(inS), width*0.9, FaceColor=colors(j, :), FaceAlpha=0.35, ...
        EdgeColor=colors(j, :), DisplayName=series(j))
    inT = seriesOfT == series(j) & ~isnan(T.(value));
    [~, atT] = ismember(T.(groups(1))(inT), xs);
    wiggle = 0.25*width*sin(7*(1:nnz(inT))');        % 点が重ならないように、少し左右にずらす
    plot(ax, atT + shift + wiggle, T.(value)(inT), ".", Color=colors(j, :), MarkerSize=11, HandleVisibility="off")
    errorbar(ax, at + shift, S.average(inS), half(inS), "k", LineStyle="none", LineWidth=1.2, ...
        HandleVisibility="off")
end
xticks(ax, 1:numel(xs))
xticklabels(ax, string(xs))
xlim(ax, [0.4 numel(xs) + 0.6])
xlabel(ax, options.XLabel, Interpreter="none")
ylabel(ax, options.YLabel, Interpreter="none")
title(ax, "棒：平均　誤差棒：" + names.(options.ErrorBar) + "　点：1 回ずつの測定", FontWeight="normal")
if m > 1
    lg = legend(ax, Location="northwest", Interpreter="none");
    title(lg, groups(2), Interpreter="none")
end
ax.YGrid = "on";
box(ax, "on")
end
