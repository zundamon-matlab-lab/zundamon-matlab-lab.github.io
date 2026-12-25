function r = rankOf(values, options)
%RANKOF 並びの 1 つ 1 つに、何位かを付ける（並べ替えはしない）
%   r = rankOf([330 312 330 298]) は [1 3 1 4]（大きい順。同じ値は同じ順位）。
%   Direction="ascend" で、小さい順の順位になる。
%   Ties は、同じ値があるときの決め方：
%     "min"    1 位が 2 つあれば、次は 3 位（スポーツの順位と同じ。既定）
%     "dense"  1 位が 2 つあっても、次は 2 位
%     "mean"   1 位と 2 位の平均の 1.5 位ずつ（順位を使う統計で使う）
%   欠けた値（NaN）の順位は NaN になる。
%
% ずんだもんmatlab研究室 29本目「sort で並べ替える」（説明用の例）
arguments
    values double {mustBeReal}
    options.Direction (1,1) string {mustBeMember(options.Direction, ["ascend" "descend"])} = "descend"
    options.Ties (1,1) string {mustBeMember(options.Ties, ["min" "dense" "mean"])} = "min"
end

r = nan(size(values));
ok = ~isnan(values);
if ~any(ok, "all")
    return
end
x = values(ok);
if options.Direction == "descend"
    x = -x;                                 % 符号を変えれば、大きい順も小さい順と同じ計算になる
end
[~, ~, group] = unique(x(:));               % 同じ値を 1 つの組にして、小さい順に番号を付ける
count = accumarray(group, 1);               % 組ごとの個数
before = cumsum(count) - count;             % 自分の組より前にいる数
switch options.Ties
    case "min"
        rank = before + 1;
    case "dense"
        rank = (1:numel(count)).';
    case "mean"
        rank = before + (count + 1)/2;
end
r(ok) = rank(group);
end
