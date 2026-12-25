function fig = newPaperFigure(style)
%NEWPAPERFIGURE 決めた大きさ・字・線の、空の図を作る
%   style は paperStyle の構造体。この図の中だけの初期値を変えるので、
%   ほかの図や、MATLAB 全体の設定には影響しない。
%   小さい図では、MATLAB が軸や凡例の字を自動で少し小さくする（9 ポイントが 8.5 になるなど）。
%   描き終わったら fontsize(fig, style.FontSize, "points") で、全部の字をそろえる。
%
% ずんだもんmatlab研究室 14本目「論文・発表に使えるグラフ」（説明用の例）
arguments
    style (1,1) struct
end
sizeCm = [style.WidthMm style.HeightMm]/10;
fig = figure(Color="w", Units="centimeters", PaperUnits="centimeters");
fig.Position(3:4) = sizeCm;                      % 画面での大きさ
fig.PaperSize = sizeCm;                          % 保存するときの紙の大きさ（図とぴったり同じ）
fig.PaperPosition = [0 0 sizeCm];

set(fig, "DefaultAxesFontSize", style.FontSize, ...
    "DefaultTextFontSize", style.FontSize, ...
    "DefaultLegendFontSize", style.FontSize, ...
    "DefaultAxesLabelFontSizeMultiplier", 1, ... % 軸の名前も同じ大きさ（既定は 1.1 倍）
    "DefaultAxesTitleFontSizeMultiplier", 1, ...
    "DefaultAxesLineWidth", 0.5, ...
    "DefaultAxesBox", "on", ...
    "DefaultLineLineWidth", style.LineWidth, ...
    "DefaultAxesColorOrder", style.colors)
if style.FontName ~= ""
    set(fig, "DefaultAxesFontName", style.FontName, "DefaultTextFontName", style.FontName, ...
        "DefaultLegendFontName", style.FontName)
end
end
