function fig = plotJudge(J, limits)
%PLOTJUDGE 項目ごとに、測った値と上限・下限の線を描く（合格と不合格を色と形で分ける）
%   J は judgeTable の結果、limits は上限・下限の表。
%
% ずんだもんmatlab研究室 3本目「繰り返しと条件分岐」（説明用の例）
arguments
    J table {mustBeNonempty}
    limits table {mustBeNonempty}
end

n = height(limits);
samples = unique(J.sample, "stable");
fig = figure(Units="centimeters", Position=[2 2 16 4.5*n], Color="w");
layout = tiledlayout(fig, n, 1, TileSpacing="compact", Padding="compact");
for k = 1:n
    part = J(J.item == limits.item(k), :);
    x = (1:height(part)).';
    ok = part.code == "ok";
    bad = ismember(part.code, ["low" "high"]);
    ax = nexttile(layout);
    hold(ax, "on")
    plot(ax, x(ok), part.value(ok), "o", Color=[0 0.45 0.74], MarkerFaceColor=[0 0.45 0.74])
    plot(ax, x(bad), part.value(bad), "x", Color=[0.85 0.33 0.1], LineWidth=2, MarkerSize=9)
    for border = [part.lower(1) part.upper(1)]
        if isfinite(border)
            yline(ax, border, "--", Color=[0.4 0.4 0.4])
        end
    end
    for lost = x(part.code == "missing").'
        xline(ax, lost, ":", "なし", LabelVerticalAlignment="middle", LabelOrientation="horizontal")
    end
    range = [part.value; part.lower(1); part.upper(1)];
    range = range(isfinite(range));
    margin = max(0.1*(max(range) - min(range)), eps(max(abs(range))));
    ylim(ax, [min(range)-margin max(range)+margin])
    xlim(ax, [0.5 height(part)+0.5])
    xticks(ax, x)
    ylabel(ax, limits.label(k) + " [" + limits.unit(k) + "]")
    grid(ax, "on")
    box(ax, "on")
    if k == n
        xticklabels(ax, samples)
    else
        xticklabels(ax, [])
    end
end
title(layout, "●：合格、×：不合格、破線：上限・下限", FontWeight="normal", FontSize=10)
end
