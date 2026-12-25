function fig = plotNewton(histories, names, starts, counts, limit)
%PLOTNEWTON 0 に近づくようす（左）と、始める値ごとの回数（右）を描く
%   histories は report.history を並べたセル配列、names はその名前。
%   counts は、始める値 starts ごとの回数（1 列目：ふつう、2 列目：行きすぎを直す）。
%   収束しなかった所は NaN にしておくと、線が切れる。
%
% ずんだもんmatlab研究室 26本目「while で収束するまで繰り返す」（説明用の例）
arguments
    histories (1,:) cell
    names (1,:) string
    starts (:,1) double
    counts (:,2) double
    limit (1,1) double
end

fig = figure(Units="centimeters", Position=[2 2 18 8], Color="w");
layout = tiledlayout(fig, 1, 2, TileSpacing="compact", Padding="compact");

ax = nexttile(layout);
marks = ["o-" "s--" "^-."];
for k = 1:numel(histories)
    H = histories{k};
    semilogy(ax, H.iteration, max(H.normF, 1e-20), marks(mod(k-1, 3) + 1), MarkerFaceColor="w", LineWidth=1.3)
    hold(ax, "on")
end
hold(ax, "off")
xlabel(ax, "くり返した回数")
ylabel(ax, "|f(x)|（0 からのずれ）")
legend(ax, names, Location="northeast", Box="off")
grid(ax, "on")

ax = nexttile(layout);
plot(ax, starts, counts(:, 1), "s--", MarkerFaceColor="w", MarkerSize=9, LineWidth=1.3)
hold(ax, "on")
plot(ax, starts, counts(:, 2), "o-", MarkerFaceColor="w", MarkerSize=5, LineWidth=1.3)
hold(ax, "off")
yline(ax, limit, ":", "上限 " + limit + " 回", HandleVisibility="off")
ylim(ax, [0 1.35*limit])
xlabel(ax, "始める値 [V]")
ylabel(ax, "収束までの回数")
legend(ax, ["ふつうのニュートン法" "行きすぎを直す"], Location="north", Box="off")
grid(ax, "on")
end
