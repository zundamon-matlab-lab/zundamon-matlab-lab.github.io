function [text, value] = explainProduct(A, B, row, column)
%EXPLAINPRODUCT 行列の掛け算 A*B の 1 か所を、手で計算する式の形で見せる
%   [text, value] = explainProduct([1 2; 3 4], [5 6; 7 8], 1, 1) は
%   text に "1×5 + 2×7 = 19"、value に 19 を返す。
%   A の row 行目と、B の column 列目を、前から順に掛けて足している。
%   手計算の答え合わせに使う。
%
% ずんだもんmatlab研究室 2本目「MATLABを動かしてみる」（説明用の例）
arguments
    A (:,:) double {mustBeNonempty}
    B (:,:) double {mustBeNonempty}
    row    (1,1) double {mustBeInteger, mustBePositive}
    column (1,1) double {mustBeInteger, mustBePositive}
end

if size(A, 2) ~= size(B, 1)
    error("explainProduct:innerSize", ...
        "A は %d×%d、B は %d×%d です。A の列の数と B の行の数が同じでないと掛けられません。", ...
        size(A, 1), size(A, 2), size(B, 1), size(B, 2))
end
if row > size(A, 1) || column > size(B, 2)
    error("explainProduct:outOfRange", "答えの大きさは %d×%d です。%d 行 %d 列はありません。", ...
        size(A, 1), size(B, 2), row, column)
end

value = 0;
terms = strings(1, size(A, 2));
for k = 1:size(A, 2)
    value = value + A(row, k)*B(k, column);
    terms(k) = signed(A(row, k)) + "×" + signed(B(k, column));
end
text = join(terms, " + ") + " = " + string(value);
end

function s = signed(x)
s = string(x);
if x < 0
    s = "(" + s + ")";                              % マイナスの数はかっこで囲む
end
end
