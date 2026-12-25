% 測ったデータから RC 回路の時定数を求める（説明用の例）
% ずんだもんmatlab研究室 39本目「分圧とRC回路」
% rc_meas.csv は、式 5*(1 - exp(-t/0.1)) にばらつきを足して作った、測ったデータのかわり
M = readmatrix(fullfile('data', 'rc_meas.csv'));   % 1列目：時刻 [s]、2列目：電圧 [V]
t = M(:, 1);  v = M(:, 2);
d = 5 - v;                         % 落ち着く 5 V までの残り
idx = d > 0.25;                    % 5 V に近い所は使わない
p = polyfit(t(idx), log(d(idx)), 1);   % log(5 - v) に直線を当てはめる
tau = -1/p(1)                      % 時定数 約 0.101 秒
figure; plot(t, v, 'o')
xlabel('時間 [s]'); ylabel('電圧 [V]')
figure; plot(t(idx), log(d(idx)), 'o', t(idx), polyval(p, t(idx)))
xlabel('時間 [s]'); ylabel('log(5 - v)')
