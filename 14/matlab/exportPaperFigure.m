function report = exportPaperFigure(fig, baseName, options)
%EXPORTPAPERFIGURE 決めた大きさのまま図を保存し、できたファイルを調べて表にする
%   report = exportPaperFigure(fig, "results/fig1", Formats=["pdf" "png" "tif"], Resolution=600)
%   表の列：file・widthMm・heightMm（できたファイルの大きさ）・minFontPt（いちばん小さい字。対数の
%           目盛りなどの上付きの字は、これより小さい）・pixels（画像の点の数）・kilobytes
%
%   動画の exportgraphics は、まわりの余白を切って保存するので、できた図の幅は、決めた幅より
%   少し小さくなる。ここでは print を使い、newPaperFigure で決めた紙の大きさのまま保存する。
%   MinFontSize [ポイント] より小さい字が図の中にあるときは、警告を出す。
%
% ずんだもんmatlab研究室 14本目「論文・発表に使えるグラフ」（説明用の例）
arguments
    fig (1,1) matlab.ui.Figure
    baseName (1,1) string
    options.Formats (1,:) string {mustBeMember(options.Formats, ["pdf" "png" "tif"])} = ["pdf" "png"]
    options.Resolution (1,1) double {mustBePositive, mustBeInteger} = 600
    options.MinFontSize (1,1) double {mustBeNonnegative} = 6
end
drawnow
sizes = get(findall(fig, "-property", "FontSize"), "FontSize");
if iscell(sizes)
    sizes = [sizes{:}];
end
pixel = 72/get(groot, "ScreenPixelsPerInch");
minFontPt = floor(min(sizes)/pixel + 1e-6)*pixel;        % 字は画素の単位に切り捨てて描かれる
if minFontPt < options.MinFontSize
    warning("exportPaperFigure:smallFont", "%g ポイントより小さい字があります（いちばん小さい字は %.2f）。", ...
        options.MinFontSize, minFontPt)
end

n = numel(options.Formats);
file = baseName + "." + options.Formats(:);
[widthMm, heightMm, kilobytes] = deal(nan(n, 1));
pixels = strings(n, 1);
for k = 1:n
    switch options.Formats(k)
        case "pdf"
            print(fig, file(k), "-dpdf", "-vector")
            box = regexp(fileread(file(k)), '/MediaBox\s*\[\s*([\d.]+)\s+([\d.]+)\s+([\d.]+)\s+([\d.]+)', ...
                'tokens', 'once');                       % PDF に書かれた紙の大きさ（1/72 インチが単位）
            if ~isempty(box)
                corner = str2double(box);
                widthMm(k)  = (corner(3) - corner(1))*25.4/72;
                heightMm(k) = (corner(4) - corner(2))*25.4/72;
            end
        otherwise
            device = "-d" + replace(options.Formats(k), "tif", "tiff");
            print(fig, file(k), device, "-r" + options.Resolution)
            image = imfinfo(file(k));
            widthMm(k)  = image.Width/options.Resolution*25.4;
            heightMm(k) = image.Height/options.Resolution*25.4;
            pixels(k) = image.Width + " x " + image.Height;
    end
    kilobytes(k) = round(dir(file(k)).bytes/1024);
end
widthMm  = round(widthMm, 1);
heightMm = round(heightMm, 1);
minFontPt = repmat(minFontPt, n, 1);
report = table(file, widthMm, heightMm, minFontPt, pixels, kilobytes);
end
