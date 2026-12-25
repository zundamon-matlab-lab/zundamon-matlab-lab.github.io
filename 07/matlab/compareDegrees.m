function C = compareDegrees(x, y, maxDegree, options)
%COMPAREDEGREES 何次の式がよいかを、1 点ずつ外して確かめる
%   C = compareDegrees(x, y, maxDegree) は、1〜maxDegree 次を当てはめて、表で返す。
%     r2       決定係数。次数を上げると必ず上がるか同じなので、これだけでは選べない
%     s        残差の標準偏差（係数の数で割り引いたもの）
%     looRmse  1 点を外して当てはめ、外した点を予想する。これを全部の点でくり返した、
%              ずれの 2 乗平均の平方根。これが小さいほど、測っていない点をよく当てる
%     yAt      At= で渡した x での式の値（測った範囲の外で、次数による違いを見る）
%   C = compareDegrees(..., At=60) のように使う。
%
% ずんだもんmatlab研究室 7本目「近似直線と近似曲線」（説明用の例）
arguments
    x (:,1) double {mustBeFinite}
    y (:,1) double {mustBeFinite, mustBeSameLength(y, x)}
    maxDegree (1,1) double {mustBeInteger, mustBePositive}
    options.At (1,1) double = NaN
end

n = numel(x);
if numel(unique(x)) < maxDegree + 2
    error("compareDegrees:tooFewPoints", ...
        "%d 次まで比べるには、違う x の点が %d 個以上必要です。", maxDegree, maxDegree + 2)
end

% x を平均 0・標準偏差 1 にそろえてから計算する（高い次数でも計算がくずれにくい）
mu = mean(x);
sigma = std(x);
z = (x - mu)/sigma;
degree = (1:maxDegree)';
[r2, s, looRmse, yAt] = deal(nan(maxDegree, 1));
total = sum((y - mean(y)).^2);
for k = 1:maxDegree
    A = z.^(k:-1:0);
    [Q, R] = qr(A, 0);
    p = R \ (Q'*y);
    residual = y - A*p;
    leverage = sum(Q.^2, 2);             % その点が、自分の所の式をどれだけ引っぱるか（0〜1）
    r2(k) = 1 - sum(residual.^2)/total;
    s(k)  = sqrt(sum(residual.^2)/(n - k - 1));
    % 1 点ずつ外して当てはめ直した答えは、残差 ÷ (1 − てこ比) で、やり直さずに求まる
    looRmse(k) = sqrt(mean((residual./(1 - leverage)).^2));
    yAt(k) = polyval(p, (options.At - mu)/sigma);
end
C = table(degree, r2, s, looRmse, yAt);
end

function mustBeSameLength(a, b)
if numel(a) ~= numel(b)
    error("compareDegrees:sizeMismatch", "x と y の数が違います（%d と %d）。", numel(b), numel(a))
end
end
