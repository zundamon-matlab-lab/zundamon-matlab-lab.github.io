function L = leaveOneOut(x, y)
%LEAVEONEOUT 点を 1 つずつ外したとき、相関係数がどれだけ変わるか
%   L = leaveOneOut(x, y) は、変わり方の大きい順に並べた表を返す。
%     index      外した点の番号
%     rWithout   その点を外したときの相関係数
%     change     全部の点を使ったときとの差
%   1 番上の点だけ change が飛び抜けて大きければ、その点に引っぱられている。
%
% ずんだもんmatlab研究室 22本目「散布図と相関係数」（説明用の例）
arguments
    x (:,1) double {mustBeFinite}
    y (:,1) double {mustBeFinite}
end

n = numel(x);
if numel(y) ~= n || n < 4
    error("leaveOneOut:size", "x と y は同じ数で、4 個以上にしてください。")
end
index = (1:n)';
rWithout = zeros(n, 1);
for k = 1:n
    keep = index ~= k;
    R = corrcoef(x(keep), y(keep));
    rWithout(k) = R(1, 2);
end
R = corrcoef(x, y);
change = rWithout - R(1, 2);
L = sortrows(table(index, rWithout, change), "change", "descend", ComparisonMethod="abs");
end
