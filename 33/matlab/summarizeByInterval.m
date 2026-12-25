function S = summarizeByInterval(t, v, width, options)
%SUMMARIZEBYINTERVAL 時刻つきの記録を、同じ長さの区切りごとにまとめる
%   S = summarizeByInterval(t, v, minutes(1)) は、t（datetime か duration）を 1 分ごとに分け、
%   区切りごとの個数・平均・標準偏差・最小・最大を表にする。
%   Origin="clock"  きりのよい時刻で分ける（datetime は、記録の始まった日の 0 時から数える。既定）
%   Origin="first"  最初の記録から数える
%
%   ・区切りは「from 以上、to 未満」。ちょうど to の記録は、次の区切りに入る。
%   ・記録が 1 つもない区切りも行を残し、n は 0、平均などは NaN にする。
%   ・coverage は、記録の間隔（真ん中の値）から考えて、あるはずの個数のうち、どれだけあるか。
%
% ずんだもんmatlab研究室 33本目「mod と floor で時刻を分ける」（説明用の例）
arguments
    t (:,1) {mustBeA(t, ["datetime" "duration"]), mustBeNonempty}
    v (:,1) double
    width (1,1) duration
    options.Origin (1,1) string {mustBeMember(options.Origin, ["clock" "first"])} = "clock"
end
if numel(t) ~= numel(v)
    error("summarizeByInterval:sizeMismatch", "時刻と値の数がちがいます（%d と %d）。", numel(t), numel(v))
end
[ms, w, zero] = toMilliseconds(t, width, options.Origin);

k = floor(ms/w);                                 % 動画の floor(t/60) と同じ。何番目の区切りか
first = min(k);
n = max(k) - first + 1;
box = k - first + 1;                             % MATLAB の番号は 1 から
from = zero + milliseconds((first + (0:n-1)')*w);
to = from + width;

good = ~isnan(v);
list = accumarray(box(good), v(good), [n 1], @(x) {x});    % 区切りごとの値（なければ空）
count   = cellfun(@numel, list);
average = cellfun(@mean, list);                  % 空の区切りは NaN になる
sd      = cellfun(@std, list);
sd(count < 2) = NaN;
[lowest, highest] = deal(nan(n, 1));
lowest(count > 0)  = cellfun(@min, list(count > 0));
highest(count > 0) = cellfun(@max, list(count > 0));
coverage = nan(n, 1);
if numel(t) > 1
    coverage = min(1, count*median(diff(sort(ms)))/w);
end
S = table(from, to, count, average, sd, lowest, highest, coverage, ...
    VariableNames=["from" "to" "n" "average" "sd" "lowest" "highest" "coverage"]);
end
