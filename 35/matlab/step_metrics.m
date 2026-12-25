function m = step_metrics(t, w, r, tr, tL)
%STEP_METRICS 応答を、いつも同じ決め方で数にする
%   m = step_metrics(t, w, r, tr, tL)
%     t・w：時刻と速さ（縦1列）、r：目標、tr：目標を変えた時刻、tL：負荷をかけた時刻
%     m.rise  立ち上がり時間：目標の 10% から 90% まで [s]
%     m.os    行き過ぎ [%]
%     m.ts    整定時間：±2% に入って、もう出なくなるまで [s]
%     m.drop  負荷での落ち込み [%]
%     m.rec   負荷から ±2% に戻るまで [s]（外に出なければ 0）
%   届かない・戻らないときは NaN。
%   10%・90%・±2% をまたぐ時刻は、記録の点の間を直線でつないで求める。
%
% ずんだもんmatlab研究室 35本目「DCモーターの速度制御を要求仕様から論文の図まで」（説明用の例）
arguments
    t (:,1) double {mustBeFinite}
    w (:,1) double {mustBeFinite}
    r (1,1) double {mustBePositive}
    tr (1,1) double
    tL (1,1) double
end
if numel(t) ~= numel(w)
    error("step_metrics:sizeMismatch", "時刻と速さの数が違います（%d と %d）。", numel(t), numel(w))
end

before = t >= tr & t < tL;
after  = t >= tL;
if ~any(before) || ~any(after)
    error("step_metrics:noData", "目標を変えたあと、または負荷をかけたあとのデータがありません。終了時間を確かめてください。")
end
tt = t(before) - tr;
ww = w(before);
m.rise = crossing(tt, ww, 0.9*r) - crossing(tt, ww, 0.1*r);
m.os   = max(0, max(ww)/r - 1)*100;
m.ts   = lastOutside(tt, ww, r);
m.drop = max(0, 1 - min(w(after))/r)*100;
m.rec  = lastOutside(t(after) - tL, w(after), r);
end

function time = crossing(t, w, level)
% 下から level を初めてこえる時刻
k = find(w >= level, 1);
if isempty(k)
    time = NaN;
elseif k == 1
    time = t(1);
else
    time = t(k-1) + (level - w(k-1))/(w(k) - w(k-1))*(t(k) - t(k-1));
end
end

function time = lastOutside(t, w, r)
% 最後に ±2% の外にいた点のあと、帯のふちをまたぐ時刻
gap = abs(w - r) - 0.02*r;
k = find(gap > 0, 1, "last");
if isempty(k)
    time = 0;
elseif k == numel(t)
    time = NaN;
else
    time = t(k) + gap(k)/(gap(k) - gap(k+1))*(t(k+1) - t(k));
end
end
