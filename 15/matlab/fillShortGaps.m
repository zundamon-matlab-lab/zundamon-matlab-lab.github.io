function [y, filled] = fillShortGaps(t, x, maxGap, options)
%FILLSHORTGAPS 短い欠けだけを埋めて、どこを埋めたかの印を返す
%   [y, filled] = fillShortGaps(t, x, maxGap) は、欠けの前後の測れた時刻の間が
%   maxGap 以下の所だけを埋める。filled は、埋めた所が 1 の並び。
%   Method は "linear"（直線。既定）・"pchip"（なめらかな曲線）・"previous"（直前の値）。
%   長い欠けと、記録の始め・終わりの欠けは NaN のまま残す（片側しか測れていないため）。
%
% ずんだもんmatlab研究室 15本目「測ったデータの欠け（NaN）の扱い」（説明用の例）
arguments
    t (:,1) double {mustBeFinite}
    x (:,1) double
    maxGap (1,1) double {mustBeNonnegative}
    options.Method (1,1) string {mustBeMember(options.Method, ["linear" "pchip" "previous"])} = "linear"
end
G = gapReport(t, x);
filled = false(size(x));
for k = find(G.gap <= maxGap)'                   % 端の欠けは gap が NaN なので、入らない
    filled(G.first(k) + (0:G.nMissing(k)-1)) = true;
end
y = x;
if any(filled)
    estimate = fillmissing(x, options.Method, SamplePoints=t, EndValues="none");
    y(filled) = estimate(filled);
end
end
