function S = summarizeByGroup(T, groups, value, options)
%SUMMARIZEBYGROUP 条件の組み合わせごとに、平均・ばらつき・信頼区間を表にする
%   S = summarizeByGroup(T, ["temperature" "sample"], "voltage") は、条件の組み合わせ 1 つを
%   1 行にした表を返す。条件の列は、数でも文字でもよい。小さい順（文字は辞書の順）に並ぶ。
%   Confidence=0.95 は、信頼区間の信頼係数。
%
%   S の列（条件の列のあと）：
%     n / nMissing     平均に使えた回数 / 値が NaN だった回数
%     average / sd     平均 / 標準偏差（1 回ごとの値の散らばり）
%     se               標準誤差 sd/√n（平均の値の確からしさ）
%     ciLow / ciHigh   平均の信頼区間（t 分布。くり返しが独立で、正規分布に近いとみなす）
%   使えた回数が 1 回の組み合わせでは、sd・se・信頼区間は NaN になる。
%
% ずんだもんmatlab研究室 30本目「条件ごとに平均を出す」（説明用の例）
arguments
    T table
    groups (1,:) string {mustBeNonempty}
    value (1,1) string
    options.Confidence (1,1) double {mustBePositive, mustBeLessThan(options.Confidence, 1)} = 0.95
end
lost = setdiff([groups value], string(T.Properties.VariableNames), "stable");
if ~isempty(lost)
    error("summarizeByGroup:missingColumn", "列がありません：%s", join(lost, "、"))
end
if ~isnumeric(T.(value))
    error("summarizeByGroup:notNumeric", "%s の列が数ではありません。CSV に文字がまざっていないか確かめてください。", value)
end

[k, S] = findgroups(T(:, groups));       % k は測定ごとに「S の何行目の条件か」（動画の unique の k と同じ役目）
if any(isnan(k))
    warning("summarizeByGroup:noCondition", "条件が空の行を %d 行除きました。", nnz(isnan(k)))
end
v = double(T.(value));
[S.n, S.nMissing] = deal(zeros(height(S), 1));
[S.average, S.sd, S.se, S.ciLow, S.ciHigh] = deal(nan(height(S), 1));

for i = 1:height(S)
    vi = v(k == i);
    good = vi(~isnan(vi));
    n = numel(good);
    S.n(i) = n;
    S.nMissing(i) = numel(vi) - n;
    if n == 0
        continue
    end
    S.average(i) = mean(good);
    if n >= 2
        S.sd(i) = std(good);
        S.se(i) = S.sd(i)/sqrt(n);
        half = tQuantile(options.Confidence, n - 1)*S.se(i);
        S.ciLow(i)  = S.average(i) - half;
        S.ciHigh(i) = S.average(i) + half;
    end
end
end
