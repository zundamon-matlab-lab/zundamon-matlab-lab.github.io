function A = areaAbove(X, Y, V, level)
%AREAABOVE 値が level 以上の範囲の面積を求める
%   格子の点を数えるかわりに、四角います目を 2 つの三角形に分け、三角形の中は値がまっすぐ
%   変わるとして、level 以上の部分の面積を足す。境目がます目の途中を通っても数えられる。
%   A.area      level 以上の面積（X と Y が m なら m^2）
%   A.known     値のわかる（NaN でない）範囲の面積
%   A.fraction  その割合（area / known）
%
% ずんだもんmatlab研究室 21本目「2次元のデータをグラフに」（説明用の例）
arguments
    X (:,:) double
    Y (:,:) double
    V (:,:) double
    level (1,1) double {mustBeFinite}
end
if ~isequal(size(X), size(Y), size(V))
    error("areaAbove:sizeMismatch", "X・Y・V は同じ大きさの行列にしてください。")
end
part = @(M) deal(M(1:end-1, 1:end-1), M(2:end, 1:end-1), M(1:end-1, 2:end), M(2:end, 2:end));
[v1, v2, v3, v4] = part(V);                      % ます目の 4 つの角の値
half = abs(diff(X(1:end-1, :), 1, 2).*diff(Y(:, 1:end-1), 1, 1))/2;    % 三角形 1 つの面積
corners = [v1(:) v2(:) v3(:); v4(:) v2(:) v3(:)];
triangle = [half(:); half(:)];

ok = ~any(isnan(corners), 2);
c = sort(corners(ok, :), 2);                     % 小さい順に lo・mid・hi
triangle = triangle(ok);
lo = c(:, 1);
mid = c(:, 2);
hi = c(:, 3);
share = zeros(size(lo));                         % 三角形の中で level 以上の割合
share(lo >= level) = 1;
one = level > mid & level < hi;                  % 角が 1 つだけ level より上
share(one) = (hi(one) - level).^2./((hi(one) - lo(one)).*(hi(one) - mid(one)));
two = level > lo & level <= mid;                 % 角が 2 つ level 以上
share(two) = 1 - (level - lo(two)).^2./((mid(two) - lo(two)).*(hi(two) - lo(two)));

A.area = sum(share.*triangle);
A.known = sum(triangle);
A.fraction = A.area/A.known;
end
