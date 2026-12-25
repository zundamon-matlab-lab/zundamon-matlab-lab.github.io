function fig = plotQuickLook(X, S)
%PLOTQUICKLOOK 測った順の点（左）と、値のちらばり（右）を、量ごとに描く
%   X は測った数（列ごとに 1 つの量）、S は quickLook の表。
%   線は平均、うすい帯は平均 ± 標準偏差。
%   左で「だんだんずれていないか」「1 つだけ飛んでいないか」、右で「かたよっていないか」を見る。
%
% ずんだもんmatlab研究室 2本目「MATLABを動かしてみる」（説明用の例）
arguments
    X (:,:) double
    S table
end

if isrow(X)
    X = X.';
end
n = size(X, 2);
fig = figure(Units="centimeters", Position=[2 2 16 5.5*n], Color="w");
layout = tiledlayout(fig, n, 3, TileSpacing="compact", Padding="compact");
blue = [0 0.447 0.741];

for k = 1:n
    label = S.name(k);
    if S.unit(k) ~= ""
        label = label + " [" + S.unit(k) + "]";
    end
    ax = nexttile(layout, [1 2]);
    hold(ax, "on")
    if ~isnan(S.std(k))
        low = S.mean(k) - S.std(k);
        patch(ax, [0 size(X,1)+1 size(X,1)+1 0], [low low low+2*S.std(k) low+2*S.std(k)], blue, ...
            FaceAlpha=0.12, EdgeColor="none")
    end
    yline(ax, S.mean(k), "-", Color=blue)
    plot(ax, 1:size(X,1), X(:, k), "o", Color=blue, MarkerFaceColor="w", LineWidth=1.2)
    for lost = find(isnan(X(:, k))).'               % 欠けた所に印を付ける
        xline(ax, lost, ":", "欠け", LabelVerticalAlignment="bottom")
    end
    xlim(ax, [0 size(X,1)+1])
    ylabel(ax, label)
    grid(ax, "on"), box(ax, "on")
    if k == n
        xlabel(ax, "測った順番 [回目]")
    end
    limits = ylim(ax) + [-0.06 0.06]*diff(ylim(ax));   % 端の点が枠に重ならないように、少し広げる
    ylim(ax, limits)

    ax = nexttile(layout);
    histogram(ax, X(:, k), edgesBetween(X(:, k)), Orientation="horizontal", FaceColor=blue)
    ylim(ax, limits)                                % 左の図と縦の目盛りをそろえる
    ax.YTickLabel = [];
    grid(ax, "on")
    if k == n
        xlabel(ax, "個数")
    end
end
title(layout, "点：測った値、線：平均、帯：平均 ± 標準偏差", FontWeight="normal", FontSize=10)
end

function edges = edgesBetween(x)
% ヒストグラムの区切りを、値と値の真ん中に置く（値が線の上に乗ると、どちらの箱に入るかがあやふやになる）
x = x(~isnan(x));
v = unique(x);
if isscalar(v)
    edges = v + [-0.5 0.5];
    return
end
step  = min(diff(v));                               % いちばん細かい間隔（表示の最小のけたにあたる）
span  = v(end) - v(1) + step;
width = step*ceil(span/step/sqrt(numel(x)) - 1e-6); % 箱の数は、個数の平方根くらいまで
edges = v(1) - step/2 + width*(0:ceil(span/width - 1e-6));
end
