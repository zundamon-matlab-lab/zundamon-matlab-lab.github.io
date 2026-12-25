function S = describeData(x, options)
%DESCRIBEDATA くり返し測った値の平均・ばらつきと、その確からしさをまとめる
%   S = describeData(x) は、次の列をもつ 1 行の表を返す。
%     n, nMissing         使った個数と、欠けていた（NaN の）個数
%     mean, median        平均、真ん中の値
%     std                 標準偏差：1 回ごとの値のばらつき
%     stdLow, stdHigh     標準偏差の信頼区間（回数が少ないと、とても広い）
%     se                  標準誤差：平均のばらつき（std ÷ √n）
%     meanLow, meanHigh   平均の信頼区間（t 分布）
%     bootLow, bootHigh   平均の信頼区間（ブートストラップ）
%     min, max            いちばん小さい値、大きい値
%   名前つきの指定：Confidence=0.95、BootstrapSamples=10000、Seed=0
%
%   ブートストラップは、測った値の中から同じ数だけ「重なりを許して」選び直し、
%   平均を何度も作って、その広がりを見る方法。正規分布を仮定しない。
%   ただし回数が少ないと、t 分布の区間より少しせまく出る。
%
% ずんだもんmatlab研究室 17本目「測った値のばらつき」（説明用の例）
arguments
    x {mustBeNumeric, mustBeVector}
    options.Confidence (1,1) double {mustBePositive, mustBeLessThan(options.Confidence, 1)} = 0.95
    options.BootstrapSamples (1,1) double {mustBeInteger, mustBePositive} = 10000
    options.Seed (1,1) double {mustBeInteger, mustBeNonnegative} = 0
end

x = double(x(:));
used = ~isnan(x);
nMissing = nnz(~used);
x = x(used);
n = numel(x);
if n < 3
    error("describeData:tooFewValues", "使える値が %d 個しかありません（3 個以上必要です）。", n)
end

m = mean(x);
s = std(x);
se = s/sqrt(n);
half = tCritical(options.Confidence, n - 1)*se;

% 標準偏差の信頼区間：(n-1)s^2/σ^2 がカイ二乗分布に従うことを使う
tail = (1 - options.Confidence)/2;
chi2 = 2*gammaincinv([1 - tail, tail], (n - 1)/2);
stdRange = s*sqrt((n - 1)./chi2);

% ブートストラップ：専用の乱数の列を使い、ほかの計算の乱数に影響しないようにする
stream = RandStream("twister", Seed=options.Seed);
pick = randi(stream, n, n, options.BootstrapSamples);
bootMean = sort(mean(x(pick), 1));
boot = interp1(linspace(0, 1, options.BootstrapSamples), bootMean, [tail, 1 - tail]);

S = table(n, nMissing, m, median(x), s, stdRange(1), stdRange(2), se, ...
    m - half, m + half, boot(1), boot(2), min(x), max(x), ...
    VariableNames=["n" "nMissing" "mean" "median" "std" "stdLow" "stdHigh" "se" ...
                   "meanLow" "meanHigh" "bootLow" "bootHigh" "min" "max"]);
end
