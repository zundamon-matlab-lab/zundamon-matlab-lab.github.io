function fig = plotSpeed(T)
%PLOTSPEED 点の数と、かかった時間の関係を、お題ごとに描く（両方とも対数の目盛り）
%
% ずんだもんmatlab研究室 32本目「for を使わずにまとめて計算」（説明用の例）
arguments
    T table
end

names = unique(T.task, "stable");
colors = [0.80 0.30 0.10; 0.10 0.35 0.70; 0.10 0.55 0.35; 0.55 0.25 0.65];
marks = ["o" "s" "^" "d"];
fig = figure(Units="centimeters", Position=[2 2 8*numel(names) 9.5], Color="w");
layout = tiledlayout(fig, 1, numel(names), TileSpacing="compact", Padding="compact");
ax = gobjects(numel(names), 1);
for k = 1:numel(names)
    ax(k) = nexttile(layout);
    part = T(T.task == names(k), :);
    labels = unique(part.label, "stable");
    for v = 1:numel(labels)
        row = part(part.label == labels(v), :);
        i = mod(v - 1, 4) + 1;
        loglog(ax(k), row.n, 1000*row.seconds, "-" + marks(i), Color=colors(i, :), ...
            MarkerFaceColor="w", LineWidth=1.3, DisplayName=labels(v))
        hold(ax(k), "on")
    end
    title(ax(k), names(k), FontWeight="normal")
    legend(ax(k), Location="northwest", Box="off")
    grid(ax(k), "on")
    set(ax(k), FontSize=10, XMinorGrid="off", YMinorGrid="off")
end
linkaxes(ax, "xy")
xlim(ax(1), [min(T.n)/1.5 1.5*max(T.n)])                  % 端の点が枠にかからないように
ylim(ax(1), 1000*[min(T.seconds)/2 30*max(T.seconds)])   % 上は凡例の場所
set(ax, XTick=10.^(floor(log10(min(T.n))):ceil(log10(max(T.n)))))
xlabel(layout, "点の数")
ylabel(layout, "1 回にかかる時間 [ms]")
end
