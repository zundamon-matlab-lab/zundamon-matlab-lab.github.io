function style = paperStyle(options)
%PAPERSTYLE 論文の図の大きさ・字・線・色を、1 つの構造体にまとめる
%   style = paperStyle(WidthMm=85, HeightMm=60, FontSize=8, LineWidth=1)
%   幅・高さは mm、字の大きさはポイント。どれも書かなければ上の値になる。
%   大きさは雑誌ごとにちがうので、必ず「投稿の手引き」の数を入れる。
%
%   字の大きさは、画面の 1 画素（Windows では 0.75 ポイント）の倍数に切り上げる。
%   MATLAB は字を画素の単位で描くので、8 ポイントのまま渡すと、できた PDF の字は
%   7.5 ポイントになり、「8 ポイント以上」という決まりより小さくなってしまう。
%
%   style.colors は、色の見え方がちがう人にも見分けやすいように選ばれた 7 色
%   （Okabe と Ito の配色）。色だけに頼らないよう、線の種類と印も一緒に変える。
%
% ずんだもんmatlab研究室 14本目「論文・発表に使えるグラフ」（説明用の例）
arguments
    options.WidthMm   (1,1) double {mustBePositive, mustBeFinite} = 85
    options.HeightMm  (1,1) double {mustBePositive, mustBeFinite} = 60
    options.FontSize  (1,1) double {mustBePositive, mustBeFinite} = 8
    options.LineWidth (1,1) double {mustBePositive, mustBeFinite} = 1
    options.FontName  (1,1) string = ""          % 書かなければ MATLAB の既定の書体
end
style = options;
pixel = 72/get(groot, "ScreenPixelsPerInch");    % 1 画素の大きさ [ポイント]
style.FontSize = ceil(options.FontSize/pixel - 1e-6)*pixel;
style.colors = [0 114 178; 213 94 0; 0 158 115; 204 121 167; 230 159 0; 86 180 233; 0 0 0]/255;
style.lines   = ["-" "--" "-." ":"];
style.markers = ["o" "^" "s" "d" "v" "p" "h"];
end
