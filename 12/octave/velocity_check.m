% 台車の位置から速度を求める（説明用の例）
% ずんだもんmatlab研究室 12本目「測定データを積分・微分する」
t = 0:0.1:2;          % 時刻 [s]（0.1 秒ごとに 21 個）
x = 0.5*t.^2;         % 位置 [m]（説明用に式で作ったデータ。本当の速度は時刻と同じ数）
% 隣どうしの差（x より1つ少ない 20 個）
diff(x)
% 区間ごとの平均の速度
v = diff(x)./diff(t);
v(1:3)
% plot(t, v) は数が合わずエラーになるので、区間の真ん中の時刻で描く
tm = (t(1:end-1) + t(2:end))/2;
figure
plot(tm, v, '-o')
hold on
plot(t, t, '--')      % 本当の速度
hold off
xlabel('時間 [s]')
ylabel('速度 [m/s]')
legend('diff（区間の真ん中）', '本当の速度', 'Location', 'northwest')
% 測った時刻ごとの傾き（x と同じ 21 個）
v2 = gradient(x, t);
v2(11)                % 1 秒のところ
v2([1 end])           % 両端は片側の点との差
figure
plot(t, v2, '-o')
hold on
plot(t, t, '--')
hold off
xlabel('時間 [s]')
ylabel('速度 [m/s]')
legend('gradient', '本当の速度', 'Location', 'northwest')
