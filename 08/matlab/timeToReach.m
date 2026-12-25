function [tRecord, tInterp] = timeToReach(t, y, level)
%TIMETOREACH 下がっていく値 y が、初めて level 以下になる時刻
%   tRecord は、level 以下を初めて記録した時刻（動画と同じ数え方）。
%   tInterp は、その 1 つ前の点と直線でつないで、ちょうど level になる時刻。
%   最後まで level 以下にならないときは、どちらも NaN。
%
%   5 分ごとの記録では、tRecord は本当の時刻より最大 5 分おそくなる。
%   ばらつきの大きいデータでは、たまたま 1 点だけ下がった所を拾うことがある。
%
% ずんだもんmatlab研究室 8本目「ファイルをまとめて処理」（説明用の例）
arguments
    t (:,1) double {mustBeFinite}
    y (:,1) double {mustBeFinite, mustBeEqualLength(y, t)}
    level (1,1) double {mustBeFinite}
end

k = find(y <= level, 1);
if isempty(k)
    tRecord = NaN;
    tInterp = NaN;
    return
end
tRecord = t(k);
if k == 1
    tInterp = t(1);          % 最初から level 以下。それより前のことはわからない
else
    ratio = (y(k-1) - level)/(y(k-1) - y(k));
    tInterp = t(k-1) + ratio*(t(k) - t(k-1));
end
end

function mustBeEqualLength(a, b)
if numel(a) ~= numel(b)
    error("timeToReach:sizeMismatch", "時刻と値の数が違います（%d と %d）。", numel(b), numel(a))
end
end
