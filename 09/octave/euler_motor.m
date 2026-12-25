% 一定のトルクで回したモーターを、オイラー法で少しずつ進めて解く（説明用の例）
% ずんだもんmatlab研究室 9本目「微分方程式を ode45 で解く」
T = 1;
J = 0.01;
b = 0.01;
dt = 0.1;                 % 進める時間の幅 [s]
t = 0:dt:10;
w = zeros(size(t));       % t と同じ数の 0 を並べた入れ物
for k = 1:numel(t)-1
    dw = (T - b*w(k))/J;          % 今の増え方
    w(k+1) = w(k) + dw*dt;        % 今の値に、増え方かける時間を足す
end
plot(t, w)
hold on
plot(t, 100*(1 - exp(-t)))
hold off
legend('オイラー法', '本当の答え')
w(11)
