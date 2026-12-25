function R = locateValue(A, target)
%LOCATEVALUE 行列の中の、最大・最小・ある数に一番近い値の「行と列の番号」を探す
%   R = locateValue(A, "max")   いちばん大きい値
%   R = locateValue(A, "min")   いちばん小さい値
%   R = locateValue(A, 5.2)     5.2 にいちばん近い値
%   R は row・col・value の表。同じ値がいくつもあれば、全部を行の順に返す。
%   欠けた値（NaN）は、ないものとして探す。番号は 1 から数える。
%
% ずんだもんmatlab研究室 1本目「MATLABってそもそも何？」（説明用の例）
arguments
    A (:,:) double {mustBeNonempty, mustBeReal}
    target (1,1) {mustBeTarget}
end

if all(isnan(A), "all")
    error("locateValue:allMissing", "値がすべて欠けています（NaN）。")
end
if isnumeric(target)
    distance = abs(A - target);
    hit = distance == min(distance, [], "all");   % 2 つの値のちょうど真ん中なら両方
elseif target == "max"
    hit = A == max(A, [], "all");                 % max・min は NaN を飛ばす
else
    hit = A == min(A, [], "all");
end
[row, col] = find(hit);
R = table(row(:), col(:), reshape(A(hit), [], 1), VariableNames=["row" "col" "value"]);
R = sortrows(R, ["row" "col"]);
end

function mustBeTarget(target)
ok = (isnumeric(target) && isfinite(target)) || ismember(string(target), ["max" "min"]);
if ~ok
    error("locateValue:badTarget", "2 つ目には ""max""・""min""・数のどれかを渡してください。")
end
end
