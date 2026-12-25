function [index, value] = findSettled(readings, tolerance, count)
%FINDSETTLED くり返し読んだ値が落ち着いたのは何回目かを探す
%   続けて count 回の値の「最大 − 最小」が tolerance 以下になったら、そこで終わる。
%   index は落ち着いた回の番号、value はその count 回の平均。
%   最後まで落ち着かなければ、どちらも NaN。
%   はかりや温度計の値が安定してから記録する、という判断を数で決めるのに使う。
%
% ずんだもんmatlab研究室 3本目「繰り返しと条件分岐」（説明用の例）
arguments
    readings (:,1) double
    tolerance (1,1) double {mustBeNonnegative}
    count (1,1) double {mustBeInteger, mustBeGreaterThanOrEqual(count, 2)}
end

index = NaN;
value = NaN;
k = count;
while k <= numel(readings)                  % 何回で終わるか前もってわからないので while
    window = readings(k-count+1:k);
    if ~any(isnan(window)) && max(window) - min(window) <= tolerance
        index = k;
        value = mean(window);
        break                               % 見つかったら、残りは読まない
    end
    k = k + 1;                              % これを忘れると終わらない
end
end
