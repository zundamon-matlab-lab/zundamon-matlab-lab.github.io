function motor = motorModel(options)
%MOTORMODEL DCモーターの数を確かめて、式と一緒に1つの構造体にまとめる
%   motor = motorModel(R=1, L=0.05, K=0.1, J=0.01, b=0.01)
%     motor.rhs(V, x)     増え方 [di/dt; dw/dt]（x = [電流; 回転の速さ]）
%     motor.steady(V)     ずっと待ったときの [電流, 回転の速さ]（答えを2つ返す）
%     motor.A, motor.B    式を dx/dt = A x + B V と書いたときの行列
%     motor.timeConstants 近づく速さを表す時定数 [s]（速い方・おそい方）
%   数を変えるときは、作り直す（式は、作ったときの数を覚えているため）。
%
% ずんだもんmatlab研究室 9本目「微分方程式を ode45 で解く」（説明用の例）
arguments
    options.R (1,1) double {mustBeFinite, mustBePositive} = 1
    options.L (1,1) double {mustBeFinite, mustBePositive} = 0.05
    options.K (1,1) double {mustBeFinite, mustBePositive} = 0.1
    options.J (1,1) double {mustBeFinite, mustBePositive} = 0.01
    options.b (1,1) double {mustBeFinite, mustBeNonnegative} = 0.01
end

motor   = options;
motor.A = [-motor.R/motor.L, -motor.K/motor.L
            motor.K/motor.J, -motor.b/motor.J];
motor.B = [1/motor.L; 0];
motor.rhs    = @(V, x) motor.A*x + motor.B*V;
motor.steady = @(V) steadyState(motor.A, motor.B, V);

% 固有値の実部の大きさの逆数が、近づく速さ（時定数）になる
motor.timeConstants = sort(-1./real(eig(motor.A))).';
end

function [i, w] = steadyState(A, B, V)
x = -A\(B*V);            % 増え方が 0 になる所
i = x(1);
w = x(2);
end
