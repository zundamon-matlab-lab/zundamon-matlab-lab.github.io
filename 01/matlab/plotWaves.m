function fig = plotWaves(x, Y, names, options)
%PLOTWAVES 行列 Y の列ごとに 1 本の線を、論文に貼る大きさで描く
%   fig = plotWaves(x, Y, names) は、横軸 x（縦 1 列）に対して、Y の各列を描く。
%   names は線の名前（Y の列の数だけ）。
%   WidthMm・HeightMm は図の大きさ [mm]、FontSize は字の大きさ [pt]。
%   2 段組みの論文の片側に入れる図は、幅 80〜90 mm くらいが多い
%   （決まりは投稿先によって違うので、投稿の手引きで確かめる）。
%
% ずんだもんmatlab研究室 1本目「MATLABってそもそも何？」（説明用の例）
arguments
    x (:,1) double {mustBeFinite}
    Y (:,:) double {mustBeReal}
    names (1,:) string
    options.WidthMm  (1,1) double {mustBePositive} = 85
    options.HeightMm (1,1) double {mustBePositive} = 60
    options.FontSize (1,1) double {mustBePositive} = 9
    options.XLabel (1,1) string = "x [rad]"
    options.YLabel (1,1) string = "sin(kx)"
end
if size(Y, 1) ~= numel(x)
    error("plotWaves:sizeMismatch", "x は %d 個、Y は %d 行です。同じ数にしてください。", ...
        numel(x), size(Y, 1))
end
if size(Y, 2) ~= numel(names)
    error("plotWaves:nameCount", "線は %d 本、名前は %d 個です。", size(Y, 2), numel(names))
end

fig = figure(Units="centimeters", Color="w", ...
    Position=[2 2 options.WidthMm/10 options.HeightMm/10]);
layout = tiledlayout(fig, 1, 1, Padding="compact");
ax = nexttile(layout);
curves = plot(ax, x, Y, LineWidth=1.2);          % 行列を渡すと、列ごとに 1 本の線になる
styles = ["-" "--" "-." ":"];                    % 色が見分けにくくても線の形でわかるように
for k = 1:numel(curves)
    curves(k).LineStyle = styles(mod(k-1, numel(styles)) + 1);
end
ax.FontSize = options.FontSize;                  % plot を呼ぶと元に戻るので、描いたあとに決める
xlabel(ax, options.XLabel)
ylabel(ax, options.YLabel)
lg = legend(ax, names, Orientation="horizontal", Box="off");
lg.Layout.Tile = "north";                        % 凡例は枠の外（線に重ならない）
xlim(ax, [x(1) x(end)])
grid(ax, "on")
box(ax, "on")
end
