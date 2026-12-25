function fig = plotField(X, Y, V, points, threshold, distance, along, ends)
%PLOTFIELD 等高線の図（測った点・しきい値の線・断面の線つき）と、断面のグラフを描く
%   points は測った場所（x と y の 2 列）、distance と along は断面の線の始まりからの距離と値、
%   ends は断面の線の両はし（1 行目が始まり、2 行目が終わり）。
%
% ずんだもんmatlab研究室 21本目「2次元のデータをグラフに」（説明用の例）
arguments
    X (:,:) double
    Y (:,:) double
    V (:,:) double
    points (:,2) double
    threshold (1,1) double
    distance (:,1) double
    along (:,1) double
    ends (2,2) double
end
fig = figure(Units="centimeters", Position=[2 2 15 16], Color="w");
layout = tiledlayout(fig, 3, 1, TileSpacing="compact", Padding="compact");

ax = nexttile(layout, [2 1]);
contourf(ax, X, Y, V, 20, LineStyle="none", HandleVisibility="off")
hold(ax, "on")
contour(ax, X, Y, V, [threshold threshold], Color="k", LineWidth=1.8, DisplayName=threshold + " ℃ の線")
plot(ax, points(:, 1), points(:, 2), "k.", MarkerSize=9, DisplayName="測った場所")
plot(ax, ends(:, 1), ends(:, 2), "--", Color=[1 0.45 0.2], LineWidth=1.5, DisplayName="断面の線")
[~, i] = max(V(:));
plot(ax, X(i), Y(i), "p", MarkerSize=13, MarkerFaceColor="r", MarkerEdgeColor="w", DisplayName="最大の場所")
axis(ax, "equal", "tight")
cb = colorbar(ax);
cb.Label.String = "温度 [℃]";
xlabel(ax, "x [m]")
ylabel(ax, "y [m]")
legend(ax, Location="northoutside", Orientation="horizontal", Box="off")

ax = nexttile(layout);
plot(ax, distance, along, LineWidth=1.5)
yline(ax, threshold, "--", threshold + " ℃")
xlabel(ax, "線の始まりからの距離 [m]")
ylabel(ax, "温度 [℃]")
grid(ax, "on")
end
