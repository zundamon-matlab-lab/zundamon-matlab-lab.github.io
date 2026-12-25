% 1分おきに測った温度の欠けを調べて、直線で埋める（説明用の例。測れなかった所は NaN）
% ずんだもんmatlab研究室 15本目「測ったデータの欠け（NaN）の扱い」
t = 0:10;                       % 時間 [分]
x = [20.1 20.5 NaN 21.4 21.8 NaN NaN 23.0 23.5 23.9 24.2];
% 欠けた所を調べる
bad = isnan(x);
fprintf('欠けは %d 回（%s 番目）\n', sum(bad), num2str(find(bad)))
% 欠けを飛ばした平均
fprintf('測れた %d 回の平均 %.1f 度\n', sum(~bad), mean(x, 'omitnan'))
% 直線で埋める（元の x は残す）
ok = ~bad;
xi = interp1(t(ok), x(ok), t);
% 測った点と、埋めた線を重ねて描く
figure
plot(t, xi, '--', t(ok), x(ok), 'o')
xlabel('時間 [分]')
ylabel('温度 [℃]')
legend('直線で埋めた線', '測れた点')
