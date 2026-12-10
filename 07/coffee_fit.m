% コーヒーの温度に近似直線と2次の近似曲線を引く（説明用の例）
% ずんだもんmatlab研究室 7本目「近似直線と近似曲線」
T = readtable('coffee.csv')
% 1次の式（直線）
p1 = polyfit(T.time, T.temp, 1)
f1 = polyval(p1, T.time);
plot(T.time, T.temp, 'o')
hold on
plot(T.time, f1)
% 2次の式（曲線）。細かい時間ごとに式の値を計算して描く
p2 = polyfit(T.time, T.temp, 2)
tt = 0:0.1:30;
f2 = polyval(p2, tt);
plot(tt, f2)
legend('測定', '直線', '2次の曲線')
hold off
% 合い具合（決定係数）
[p2, S] = polyfit(T.time, T.temp, 2)
S.rsquared
[p1, S1] = polyfit(T.time, T.temp, 1);
S1.rsquared
% 測った範囲（30分まで）の外を見積もると
polyval(p2, 60)
polyval(p1, 60)
