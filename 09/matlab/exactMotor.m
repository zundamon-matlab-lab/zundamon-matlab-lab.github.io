function data = exactMotor(motor, voltage, t, initialState)
%EXACTMOTOR 一定の電圧のときの、式で書ける答え（行列の指数関数）
%   data = exactMotor(motor, 10, t) は、時刻 t の電流 i と速さ w の表を返す。
%     x(t) = x∞ + e^(At) (x0 − x∞)
%   ode45 の答えがどれだけ合っているかを確かめるのに使う。電圧が時間で変わるときは使えない。
%
% ずんだもんmatlab研究室 9本目「微分方程式を ode45 で解く」（説明用の例）
arguments
    motor (1,1) struct
    voltage (1,1) double {mustBeFinite}
    t (:,1) double {mustBeNonnegative}
    initialState (2,1) double = [0; 0]
end

[iEnd, wEnd] = motor.steady(voltage);
final = [iEnd; wEnd];
x = zeros(2, numel(t));
for k = 1:numel(t)
    x(:, k) = final + expm(motor.A*t(k))*(initialState - final);
end
data = table(t, x(1, :).', x(2, :).', VariableNames=["t" "i" "w"]);
end
