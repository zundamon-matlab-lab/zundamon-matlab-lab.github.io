% コーヒーの温度に近似直線と2次の近似曲線を引く：GNU Octave・R2024a より前の MATLAB 用（説明用の例）
% ずんだもんmatlab研究室 7本目「近似直線と近似曲線」
% データを読み込む（1, 0：1行目の見出しを飛ばす。ここでは行と列を0から数える）
D = csvread('coffee.csv', 1, 0);
T.time = D(:, 1);   % 時間 [分]
T.temp = D(:, 2);   % 温度 [℃]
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
% 合い具合（決定係数）を、式で計算する
total = sum((T.temp - mean(T.temp)).^2);
R2_2 = 1 - sum((T.temp - polyval(p2, T.time)).^2) / total
R2_1 = 1 - sum((T.temp - f1).^2) / total
% 測った範囲（30分まで）の外を見積もると
polyval(p2, 60)
polyval(p1, 60)
