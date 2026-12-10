% 慣性モーメント J を変えて、回転の速さの上がり方を比べる（説明用の例）
% ずんだもんmatlab研究室 9本目「微分方程式を ode45 で解く」
T = 1;
b = 0.01;
Js = [0.01 0.02 0.04];
for k = 1:numel(Js)
    J = Js(k);
    f = @(t, w) (T - b*w)/J;
    [t, w] = ode45(f, [0 10], 0);
    plot(t, w)
    hold on
end
hold off
xlabel('時間 [s]')
ylabel('回転の速さ [rad/s]')
legend('J = 0.01', 'J = 0.02', 'J = 0.04')
