function m = step_metrics(t, w, r, tr, tL)
% 応答を評価する（説明用の例）
% ずんだもんmatlab研究室 35本目「DCモーターの速度制御を要求仕様から論文の図まで」
% t・w：時刻と速さ（縦1列）、r：目標、tr：目標を変えた時刻、tL：負荷をかけた時刻
% m.rise 立ち上がり時間（10→90%）、m.os 行き過ぎ [%]、m.ts 整定時間（±2%）、
% m.drop 負荷での落ち込み [%]、m.rec 負荷から ±2% に戻るまでの時間（区間にデータがあることが前提）
k = t >= tr & t < tL;
tt = t(k) - tr;  ww = w(k);
k10 = find(ww >= 0.1*r, 1);
k90 = find(ww >= 0.9*r, 1);
if isempty(k10) || isempty(k90)
    m.rise = NaN;
else
    m.rise = tt(k90) - tt(k10);
end
m.os = max(0, (max(ww) - r)/r*100);
out = abs(ww - r) > 0.02*r;
kl = find(out, 1, 'last');
if isempty(kl)
    m.ts = 0;
elseif kl == numel(tt)
    m.ts = NaN;
else
    m.ts = tt(kl+1);
end
k2 = t >= tL;
t2 = t(k2) - tL;  w2 = w(k2);
m.drop = max(0, (r - min(w2))/r*100);
out2 = abs(w2 - r) > 0.02*r;
kl2 = find(out2, 1, 'last');
if isempty(kl2)
    m.rec = 0;
elseif kl2 == numel(t2)
    m.rec = NaN;
else
    m.rec = t2(kl2+1);
end
end
