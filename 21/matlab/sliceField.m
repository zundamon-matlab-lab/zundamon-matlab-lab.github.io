function [distance, along] = sliceField(X, Y, V, from, to, n)
%SLICEFIELD 2 点を結ぶ線にそった値（断面）を取り出す
%   [distance, along] = sliceField(X, Y, V, [x1 y1], [x2 y2], n) は、線を n 個の点に分け、
%   始まりからの距離 distance と、そこでの値 along を返す。格子の外と、値のない所は NaN。
%
% ずんだもんmatlab研究室 21本目「2次元のデータをグラフに」（説明用の例）
arguments
    X (:,:) double
    Y (:,:) double
    V (:,:) double
    from (1,2) double {mustBeFinite}
    to (1,2) double {mustBeFinite}
    n (1,1) double {mustBeInteger, mustBeGreaterThan(n, 1)} = 201
end
if isequal(from, to)
    error("sliceField:samePoint", "始まりと終わりに、ちがう点を入れてください。")
end
xs = linspace(from(1), to(1), n)';
ys = linspace(from(2), to(2), n)';
distance = hypot(xs - from(1), ys - from(2));
along = interp2(X, Y, V, xs, ys, "linear");
end
