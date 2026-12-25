function [ms, w, zero] = toMilliseconds(t, width, origin)
%TOMILLISECONDS 時刻と区切りの幅を、ミリ秒の整数に直す
%   小数の秒のまま割ると、0.3/0.1 が 2.9999… になり、floor で 1 つ前の区切りに入ることがある。
%   ミリ秒の整数にしてから割れば、このまちがいが起きない（動画の「ミリ秒の整数で持つ」）。
%   zero は、数え始めの時刻。
%
% ずんだもんmatlab研究室 33本目「mod と floor で時刻を分ける」（説明用の例）
arguments
    t (:,1)
    width (1,1) duration
    origin (1,1) string
end
w = round(milliseconds(width));
if ~(w >= 1) || abs(milliseconds(width) - w) > 1e-6
    error("toMilliseconds:badWidth", "区切りの幅は、1 ミリ秒以上の、ミリ秒で割り切れる長さにしてください。")
end
if origin == "first"
    zero = min(t);
elseif isdatetime(t)
    zero = dateshift(min(t), "start", "day");
else
    zero = seconds(0);
end
ms = round(milliseconds(t - zero));
end
