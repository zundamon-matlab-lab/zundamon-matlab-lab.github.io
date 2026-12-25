function S = rankStability(average, se, options)
%RANKSTABILITY 測り直したら順位がどれくらい入れかわるかを、乱数でまねて調べる
%   S = rankStability(average, se)
%     average  試料ごとの平均、se 平均の標準誤差（標準偏差/√回数）
%   S は 1 行が 1 試料の表。
%     pFirst   1 位（いちばん大きい）になった割合
%     rankLow・rankHigh   95% の回で入っていた順位の範囲
%
%   平均が正規分布（平均 average、標準偏差 se）でばらつくとみなして、Trials 回まねる。
%   se も測ったデータから求めた値なので、答えは目安。欠けた試料は NaN になる。
%
% ずんだもんmatlab研究室 29本目「sort で並べ替える」（説明用の例）
arguments
    average (:,1) double
    se (:,1) double {mustBeSameLength(se, average)}
    options.Trials (1,1) double {mustBeInteger, mustBePositive} = 10000
    options.Seed (1,1) double {mustBeInteger, mustBeNonnegative} = 0
end

ok = ~isnan(average) & ~isnan(se);
if any(se(ok) < 0)
    error("rankStability:negative", "標準誤差に、マイナスの数が入っています。")
end
n = nnz(ok);
stream = RandStream("mt19937ar", Seed=options.Seed);          % 毎回同じ乱数。ほかの計算の乱数には影響しない
X = average(ok) + se(ok).*randn(stream, n, options.Trials);   % 行：試料、列：まねた 1 回
[~, order] = sort(X, 1, "descend");                           % 列ごとに並べる
[~, position] = sort(order, 1);                               % もう一度並べると、試料ごとの順位になる
position = sort(position, 2);                                 % 試料ごとに、順位を小さい順に
low  = max(1, round(0.025*options.Trials));
high = min(options.Trials, round(0.975*options.Trials));

[pFirst, rankLow, rankHigh] = deal(nan(numel(average), 1));
pFirst(ok)   = mean(position == 1, 2);
rankLow(ok)  = position(:, low);
rankHigh(ok) = position(:, high);
S = table(pFirst, rankLow, rankHigh);
end

function mustBeSameLength(a, b)
if numel(a) ~= numel(b)
    error("rankStability:sizeMismatch", "平均は %d 個、標準誤差は %d 個です。", numel(b), numel(a))
end
end
