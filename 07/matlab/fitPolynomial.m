function fit = fitPolynomial(x, y, degree, options)
%FITPOLYNOMIAL 多項式を当てはめ、係数の信頼区間も求める
%   fit = fitPolynomial(x, y, degree) は、polyfit で degree 次の式を当てはめ、
%   次の中身をもつ構造体を返す。
%     coefficients  係数の表（estimate：値、se：標準誤差、low・high：信頼区間）
%     p, S          polyfit の答え（polyval にそのまま渡せる）
%     s             点のばらつきの見積もり（残差の標準偏差。y と同じ単位）
%     r2, adjR2     決定係数と、係数の数で割り引いた決定係数
%     xRange        測った x の範囲（この外は外挿になる）
%   fit = fitPolynomial(..., Confidence=0.99) で、信頼区間の割合を変えられる。
%
%   信頼区間は、測るたびのずれが「互いに関係なく、同じくらいの大きさで、
%   正規分布に近い」と考えたときの値。x の誤差は、ないものとして計算する。
%
% ずんだもんmatlab研究室 7本目「近似直線と近似曲線」（説明用の例）
arguments
    x (:,1) double {mustBeFinite}
    y (:,1) double {mustBeFinite, mustBeSameLength(y, x)}
    degree (1,1) double {mustBeInteger, mustBeNonnegative}
    options.Confidence (1,1) double {mustBePositive, mustBeLessThan(options.Confidence, 1)} = 0.95
end

nCoef = degree + 1;
if numel(unique(x)) < nCoef || numel(x) <= nCoef
    error("fitPolynomial:tooFewPoints", ...
        "%d 次の式の信頼区間には、点が %d 個以上（x の値は %d 種類以上）必要です。", ...
        degree, nCoef + 1, nCoef)
end

[p, S] = polyfit(x, y, degree);          % S.R：QR 分解の R、S.normr：残差の大きさ、S.df：自由度
s = S.normr/sqrt(S.df);
rInv = S.R \ eye(nCoef);                 % 係数の共分散は s^2*(rInv*rInv')
se = s*sqrt(sum(rInv.^2, 2));
t = tCritical(options.Confidence, S.df);

estimate = p(:);
low  = estimate - t*se;
high = estimate + t*se;
fit.coefficients = table(estimate, se, low, high, RowNames=termNames(degree));
fit.degree = degree;
fit.p  = p;
fit.S  = S;
fit.s  = s;
total  = sum((y - mean(y)).^2);
fit.r2 = 1 - S.normr^2/total;
fit.adjR2 = 1 - s^2/(total/(numel(y) - 1));
fit.xRange = [min(x) max(x)];
fit.confidence = options.Confidence;
fit.t  = t;                              % 信頼区間に使った t の値
end

function t = tCritical(confidence, df)
% t 分布で、真ん中に confidence の割合が入る幅。基本の関数 betaincinv だけで求める
b = betaincinv(confidence, 1/2, df/2);
t = sqrt(df*b/(1 - b));
end

function names = termNames(degree)
% 係数の並び（次数の高い方から）に合わせた名前
names = "x^" + (degree:-1:0);
names(end) = "constant";
if degree >= 1
    names(end-1) = "x";
end
end

function mustBeSameLength(a, b)
if numel(a) ~= numel(b)
    error("fitPolynomial:sizeMismatch", "x と y の数が違います（%d と %d）。", numel(b), numel(a))
end
end
