% 測ったデータ（sensor.csv）を移動平均でなめらかにする：GNU Octave 用（説明用の例）
% ずんだもんmatlab研究室 11本目「測定データのノイズを減らす」
% readtable の代わりに、csvread で読む（1, 0：1行目の見出しを飛ばす。1列目が時刻、2列目が電圧）
A = csvread('sensor.csv', 1, 0);
t = A(:, 1);
x = A(:, 2);
% 窓の幅（点の数）。1秒に1000回測ったデータで、0.02秒分を平均する
k = 20;
% 元のデータ x は残し、なめらかにした結果は別の名前 y に入れる
y = movmean(x, k);
figure
plot(t, x)
hold on
plot(t, y, 'LineWidth', 2)
hold off
xlabel('時間 [s]')
legend('元の信号', '移動平均')
