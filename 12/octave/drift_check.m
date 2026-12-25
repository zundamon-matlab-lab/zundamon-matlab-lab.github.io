% 加速度の小さなずれを積分すると、どれだけずれるか（説明用の例）
% ずんだもんmatlab研究室 12本目「測定データを積分・微分する」
t = 0:0.5:60;                  % 時刻 [s]
a = 0.01*ones(size(t));        % 止まっているのに出る加速度のずれ [m/s^2]
dv = cumtrapz(t, a);           % 速度のずれ [m/s]（最初は 0）
dx = cumtrapz(t, dv);          % 位置のずれ [m]（最初は 0）
dv(end)                        % 60 秒後の速度のずれ
dx(end)                        % 60 秒後の位置のずれ
figure
subplot(2, 1, 1)
plot(t, dv)
ylabel('速度のずれ [m/s]')
subplot(2, 1, 2)
plot(t, dx)
xlabel('時間 [s]')
ylabel('位置のずれ [m]')
