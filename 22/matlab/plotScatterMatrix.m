function fig = plotScatterMatrix(T, labels)
%PLOTSCATTERMATRIX 全部の組の散布図（左下）と相関係数（右上）を 1 枚に並べる
%   相関係数だけを見ると、外れた点や曲がった関係を見落とすので、必ず図と一緒に見る。
%
% ずんだもんmatlab研究室 22本目「散布図と相関係数」（説明用の例）
arguments
    T table
    labels (1,:) string = string(T.Properties.VariableNames)
end

k = width(T);
C = correlationTable(T);
names = string(T.Properties.VariableNames);
limits = zeros(k, 2);
edges = cell(1, k);
for i = 1:k                                              % 列ごとに、目盛りの範囲と棒の区切りを決める
    x = T{~isnan(T{:, i}), i};
    limits(i, :) = [min(x) max(x)] + 0.1*(max(x) - min(x))*[-1 1];
    edges{i} = linspace(min(x), max(x), max(5, ceil(sqrt(numel(x)))) + 1);
end
fig = figure(Units="centimeters", Position=[2 2 5*k 5*k], Color="w");
layout = tiledlayout(fig, k, k, TileSpacing="compact", Padding="compact");
for i = 1:k
    for j = 1:k
        ax = nexttile(layout);
        if i == j
            count = histcounts(T{:, i}, edges{i});
            histogram(ax, BinEdges=edges{i}, BinCounts=count, FaceColor=[0.66 0.79 0.95], ...
                EdgeColor=[0.10 0.35 0.70])
            set(ax, XLim=limits(i, :), YLim=[0 max(count) + 1])
        elseif i > j
            x = T{:, j};
            y = T{:, i};
            plot(ax, x, y, "o", Color=[0.80 0.30 0.10], MarkerFaceColor="w", LineWidth=1.2)
            set(ax, XLim=limits(j, :), YLim=limits(i, :))
        else
            row = C(C.var1 == names(i) & C.var2 == names(j), :);
            tint = [0.66 0.79 0.95];                     % 正は青、負は赤。0 から離れるほど濃い
            if row.r < 0
                tint = [0.97 0.75 0.70];
            end
            tint = 1 - abs(row.r)*(1 - tint);
            set(ax, Color=tint, XLim=[0 1], YLim=[0 1])
            text(ax, 0.5, 0.58, compose("%.3f", row.r), FontSize=15, HorizontalAlignment="center")
            text(ax, 0.5, 0.34, compose("%.3f〜%.3f", row.low, row.high), FontSize=9, ...
                HorizontalAlignment="center")
        end
        set(ax, FontSize=9, Box="on")
        if i < j
            set(ax, XTick=[], YTick=[])
        end
        if i == k
            xlabel(ax, labels(j))
        end
        if j == 1
            ylabel(ax, labels(i))
        end
    end
end
title(layout, "左下：散布図　対角：回数　右上：相関係数と 95% 信頼区間", FontSize=10)
end
