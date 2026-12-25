function C = correlationTable(T, options)
%CORRELATIONTABLE 表の列どうしの相関係数を、全部の組について求める
%   C = correlationTable(T) の列：
%     var1, var2   組にした列の名前
%     n            使った組の数（どちらかが NaN の行は、その組だけから除く）
%     r            ピアソンの相関係数：直線に近く並ぶ度合い（corrcoef と同じ）
%     low, high    r の信頼区間（フィッシャーの z 変換）
%     p            p 値：本当は相関がないのに、偶然これ以上 0 から離れる確率
%     rho, pRho    スピアマンの順位相関と p 値：値を順位に直してから r を求める。
%                  曲がっていても、ずっと上がる関係なら 1 に近く、飛び離れた値にも強い
%                  （pRho は近似。順位がぴったりそろうと 0 と出るので、「p < 0.001」のように書く）
%   名前つきの指定：Confidence=0.95
%
%   low・high・p は、組どうしが互いに関係なく測られ、正規分布に近いときの値。
%   組が多いと、偶然だけで p が小さくなる組も出てくるので、p だけで決めない。
%
% ずんだもんmatlab研究室 22本目「散布図と相関係数」（説明用の例）
arguments
    T table
    options.Confidence (1,1) double {mustBePositive, mustBeLessThan(options.Confidence, 1)} = 0.95
end

names = string(T.Properties.VariableNames);
if numel(names) < 2 || ~all(varfun(@isnumeric, T, OutputFormat="uniform"))
    error("correlationTable:notNumeric", "数の列が 2 つ以上ある表を渡してください。")
end
pairs = nchoosek(1:numel(names), 2);
m = size(pairs, 1);
var1 = names(pairs(:, 1))';
var2 = names(pairs(:, 2))';
[n, r, low, high, p, rho, pRho] = deal(nan(m, 1));
z = sqrt(2)*erfinv(options.Confidence);      % 95% なら 1.96

for k = 1:m
    x = double(T{:, pairs(k, 1)});
    y = double(T{:, pairs(k, 2)});
    keep = ~isnan(x) & ~isnan(y);
    x = x(keep);
    y = y(keep);
    n(k) = numel(x);
    if n(k) < 4
        error("correlationTable:tooFewPairs", "%s と %s の組が %d 個しかありません（4 個以上必要です）。", ...
            var1(k), var2(k), n(k))
    end
    [r(k), p(k)] = pearson(x, y);
    [rho(k), pRho(k)] = pearson(averageRank(x), averageRank(y));
    half = z/sqrt(n(k) - 3);                 % atanh(r) のばらつきは、およそ 1/√(n-3)
    low(k)  = tanh(atanh(r(k)) - half);
    high(k) = tanh(atanh(r(k)) + half);
end
C = table(var1, var2, n, r, low, high, p, rho, pRho);
end

function [r, p] = pearson(x, y)
R = corrcoef(x, y);
r = R(1, 2);
df = numel(x) - 2;
p = betainc(max(1 - r^2, 0), df/2, 1/2);     % t = r√(df/(1-r²)) の両側の確率と同じ
end

function rank = averageRank(x)
% 小さい順の順位。同じ値には、順位の平均を付ける（例：2 位と 3 位が同じなら、どちらも 2.5）
[~, ~, group] = unique(x);
count = accumarray(group, 1);
last = cumsum(count);
middle = last - (count - 1)/2;
rank = middle(group);
end
