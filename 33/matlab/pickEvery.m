function idx = pickEvery(t, width, options)
%PICKEVERY きまった間隔の時刻に、いちばん近い記録の番号を返す
%   idx = pickEvery(t, seconds(10)) で、t(idx) と v(idx) が 10 秒ごとの記録になる。
%   動画の mod(k, 10) == 0 は、時刻がぴったり割り切れる記録だけを選ぶ。本物の記録は
%   9.98 秒・20.01 秒のように少しずれるので、ここでは「いちばん近いもの」を選ぶ。
%   Origin は "clock"（きりのよい時刻。既定）か "first"（最初の記録から数える）。
%   Tolerance より離れた記録しかない時刻は、抜かす（既定は、記録の間隔の半分）。
%
% ずんだもんmatlab研究室 33本目「mod と floor で時刻を分ける」（説明用の例）
arguments
    t (:,1) {mustBeA(t, ["datetime" "duration"]), mustBeNonempty}
    width (1,1) duration
    options.Origin (1,1) string {mustBeMember(options.Origin, ["clock" "first"])} = "clock"
    options.Tolerance (1,1) duration = seconds(NaN)
end
[ms, w] = toMilliseconds(t, width, options.Origin);
limit = milliseconds(options.Tolerance);
if isnan(limit)
    limit = 0;
    if numel(t) > 1
        limit = median(diff(sort(ms)))/2;
    end
end
k = round(ms/w);                                 % いちばん近い区切りの番号
away = abs(ms - k*w);                            % そこからの離れ具合 [ミリ秒]
near = find(away <= limit);
[~, order] = sortrows([k(near) away(near)]);     % 区切りの順、同じ区切りの中では近い順
near = near(order);
[~, first] = unique(k(near), "first");
idx = near(first);
end
