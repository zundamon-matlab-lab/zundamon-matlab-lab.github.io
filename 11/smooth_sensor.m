% 測ったデータ（sensor.csv）を移動平均でなめらかにする（説明用の例）
% ずんだもんmatlab研究室 11本目「測定データのノイズを減らす」
% 測ったデータを読み込む（ファイル名と列の名前は例）
T = readtable('sensor.csv');
t = T.time;
x = T.volt;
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
