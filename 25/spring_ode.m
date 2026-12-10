% ばねの揺れを ode45 で解く（説明用の例）
% ずんだもんmatlab研究室 25本目「ばねの振動を ode45 で解く」
m = 1;      % おもりの質量 [kg]
k = 100;    % ばね定数 [N/m]
c = 2;      % ダンパーの係数 [N・s/m]
% y(1)：位置 [m]、y(2)：速度 [m/s]
f = @(t, y) [y(2); (-k*y(1) - c*y(2)) / m];
[t, Y] = ode45(f, [0 5], [0.1; 0]);
subplot(2, 1, 1)
plot(t, Y(:, 1))
ylabel('位置 [m]')
subplot(2, 1, 2)
plot(t, Y(:, 2))
xlabel('時刻 [s]')
ylabel('速度 [m/s]')
