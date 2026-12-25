function m = stepMetrics(t, y, target, options)
%STEPMETRICS 目標を 0 から target に変えたときの応答を、いつも同じ決め方で数にする
%   m = stepMetrics(t, y, 40) は、次の値の入った構造体を返す。
%     rise        立ち上がり時間：目標の 10% から 90% まで [s]
%     overshoot   行き過ぎ：目標を超えた分 [%]
%     settling    整定時間：±Band に入って、もう出なくなるまで [s]
%     finalError  最後（区間の終わり 5%）の平均のずれ [target と同じ単位]
%     drop        負荷をかけたあとの落ち込み [%]（LoadTime を渡したとき）
%     recovery    負荷をかけてから ±Band に戻るまで [s]
%   届かない・戻らないときは NaN。StartTime は目標を変えた時刻、Band は 0.02（±2%）。
%
% ずんだもんmatlab研究室 34本目「PID制御でモーターの回転数を合わせる」（説明用の例）
arguments
    t (:,1) double {mustBeFinite}
    y (:,1) double {mustBeFinite}
    target (1,1) double {mustBePositive}
    options.StartTime (1,1) double = 0
    options.LoadTime (1,1) double = NaN
    options.Band (1,1) double {mustBePositive, mustBeLessThan(options.Band, 1)} = 0.02
end
if numel(t) ~= numel(y)
    error("stepMetrics:sizeMismatch", "時刻と値の数が違います（%d と %d）。", numel(t), numel(y))
end

loadTime = options.LoadTime;
if isnan(loadTime), loadTime = Inf; end
first  = t >= options.StartTime & t < loadTime;
tt = t(first) - options.StartTime;
yy = y(first);

k10 = find(yy >= 0.1*target, 1);
k90 = find(yy >= 0.9*target, 1);
m.rise = NaN;
if ~isempty(k90)
    m.rise = tt(k90) - tt(k10);
end
m.overshoot  = max(0, max(yy)/target - 1)*100;
m.settling   = lastOutside(tt, yy, target, options.Band);
tail = tt >= tt(end) - 0.05*(tt(end) - tt(1));
m.finalError = target - mean(yy(tail));

if isfinite(loadTime)
    after = t >= loadTime;
    m.drop     = max(0, 1 - min(y(after))/target)*100;
    m.recovery = lastOutside(t(after) - loadTime, y(after), target, options.Band);
end
end

function time = lastOutside(t, y, target, band)
% 最後に帯の外にいた点の、次の点の時刻
k = find(abs(y - target) > band*target, 1, "last");
if isempty(k)
    time = 0;
elseif k == numel(t)
    time = NaN;
else
    time = t(k+1);
end
end
