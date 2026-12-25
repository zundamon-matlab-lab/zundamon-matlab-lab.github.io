function [low, high, values] = bootstrapCorrelation(x, y, options)
%BOOTSTRAPCORRELATION 相関係数の区間を、選び直しをくり返して求める
%   [low, high] = bootstrapCorrelation(x, y) は、測った組の中から、同じ数だけ
%   「重なりを許して」選び直して相関係数を求めることを Samples 回くり返し、
%   真ん中の 95% が入る範囲を返す。3 番目の答えは、くり返しで出た全部の値。
%   名前つきの指定：Samples=10000、Confidence=0.95、Seed=0
%
%   1 つの点に引っぱられているデータでは、その点が選ばれた回と選ばれなかった回で
%   値が大きく変わるので、区間がとても広くなる。
%
% ずんだもんmatlab研究室 22本目「散布図と相関係数」（説明用の例）
arguments
    x (:,1) double {mustBeFinite}
    y (:,1) double {mustBeFinite}
    options.Samples (1,1) double {mustBeInteger, mustBePositive} = 10000
    options.Confidence (1,1) double {mustBePositive, mustBeLessThan(options.Confidence, 1)} = 0.95
    options.Seed (1,1) double {mustBeInteger, mustBeNonnegative} = 0
end

n = numel(x);
if numel(y) ~= n || n < 4
    error("bootstrapCorrelation:size", "x と y は同じ数で、4 個以上にしてください。")
end
stream = RandStream("twister", Seed=options.Seed);
pick = randi(stream, n, n, options.Samples);     % 1 列が 1 回ぶんの選び直し（組のまま選ぶ）
dx = x(pick) - mean(x(pick), 1);
dy = y(pick) - mean(y(pick), 1);
values = sum(dx.*dy, 1)./sqrt(sum(dx.^2, 1).*sum(dy.^2, 1));
values = sort(values(~isnan(values)));           % 同じ点ばかり選ばれた回は計算できないので除く
tail = (1 - options.Confidence)/2;
limits = interp1(linspace(0, 1, numel(values)), values, [tail, 1 - tail]);
low = limits(1);
high = limits(2);
end
