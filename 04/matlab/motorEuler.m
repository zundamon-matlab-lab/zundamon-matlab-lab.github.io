function [t, w] = motorEuler(p, stopTime, dt)
%MOTOREULER 同じ式を、オイラー法で dt 秒ずつ進めて解く
%   次の速さ ≈ 今の速さ + 増え方 × dt を、stopTime 秒ぶんくり返す（動画の「どうやって計算している？」）。
%   Simulink のソルバーを ode1、固定ステップを dt にしたときと、同じ計算になる。
%
% ずんだもんmatlab研究室 4本目「Simulinkってなに？」（説明用の例）
arguments
    p (1,1) struct
    stopTime (1,1) double {mustBePositive}
    dt (1,1) double {mustBePositive}
end

n = round(stopTime/dt);
if abs(n*dt - stopTime) > 1e-9*stopTime
    error("motorEuler:badStep", "終了時間 %g 秒を、刻み %g 秒で割り切れません。", stopTime, dt)
end
if p.b > 0 && dt >= 2*p.J/p.b
    warning("motorEuler:unstable", "刻みが時定数の 2 倍以上です。答えが暴れます（%g 秒より小さくする）。", 2*p.J/p.b)
end
t = (0:n)'*dt;
w = [p.w0; zeros(n, 1)];
for k = 1:n
    dw = (p.T - p.b*w(k))/p.J;      % 増え方 = (トルク − ブレーキ) ÷ J
    w(k+1) = w(k) + dw*dt;
end
end
