function fig = plotSeries(D, options)
%PLOTSERIES 表の 2 列目からを、1 列目を横軸にして、1 枚の図に重ねて描く
%   fig = plotSeries(D, Labels=…, XLabel=…, YLabel=…) 。列はいくつでもよい。
%   色・印・線の種類を全部変えるので、白黒で印刷しても見分けられる。欠けた所（NaN）で線は切れる。
%   XLim・YLim で軸の範囲を決められる。はみ出して見えなくなる点があるときは、警告を出す。
%
% ずんだもんmatlab研究室 5本目「データを読み込んでグラフに」（説明用の例）
arguments
    D table
    options.Labels (1,:) string = string(D.Properties.VariableNames(2:end))
    options.XLabel (1,1) string = string(D.Properties.VariableNames(1))
    options.YLabel (1,1) string = ""
    options.XLim double = []
    options.YLim double = []
    options.SizeCm (1,2) double {mustBePositive} = [14 9]
end
m = width(D) - 1;
if numel(options.Labels) ~= m
    error("plotSeries:labelCount", "凡例の名前は %d 個ですが、列は %d 本です。", numel(options.Labels), m)
end

fig = figure(Units="centimeters", Position=[2 2 options.SizeCm], Color="w");
ax = axes(fig);
hold(ax, "on")
colors = lines(m);
marks  = ["o" "^" "s" "d" "v" "p" "h"];
styles = ["-" "--" "-." ":"];
x = D{:, 1};
for k = 1:m
    plot(ax, x, D{:, k+1}, styles(mod(k-1, numel(styles)) + 1) + marks(mod(k-1, numel(marks)) + 1), ...
        Color=colors(k, :), MarkerFaceColor="w", LineWidth=1.5, DisplayName=options.Labels(k))
end
if ~isempty(options.XLim)
    xlim(ax, options.XLim)
end
if ~isempty(options.YLim)
    ylim(ax, options.YLim)
end

% 決めた範囲の外にある点は、図に出ない。気づかないまま使わないように知らせる
xr = xlim(ax);
yr = ylim(ax);
Y = D{:, 2:end};
hidden = nnz(~isnan(Y) & (Y < yr(1) | Y > yr(2) | x < xr(1) | x > xr(2)));
if hidden > 0
    warning("plotSeries:outOfRange", "軸の範囲の外にあって、図に出ない点が %d 個あります。", hidden)
end

legend(ax, Location="northeast", Interpreter="none")
xlabel(ax, options.XLabel, Interpreter="none")
ylabel(ax, options.YLabel, Interpreter="none")
grid(ax, "on")
box(ax, "on")
ax.FontSize = 11;
end
