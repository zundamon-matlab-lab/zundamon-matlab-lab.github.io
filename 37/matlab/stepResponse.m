function [y, m] = stepResponse(num, den, t)
%STEPRESPONSE 伝達関数のステップ応答（入力を 0 から 1 に変えたときの出力）
%   [y, m] = stepResponse(num, den, t) は、等間隔の時刻 t（0 から始める）での出力 y と、
%     m.final      落ち着く値
%     m.overshoot  行き過ぎ [%]
%     m.settling   落ち着く値の ±2% に入ったままになる時刻 [s]（t の中で入らなければ NaN）
%   を返す。不安定なときは、m の数はどれも NaN。
%   刻みの間を行列の指数関数（expm）で正確に進めるので、刻みを粗くしても y はずれない。
%
% ずんだもんmatlab研究室 37本目「伝達関数とボード線図」（説明用の例）
arguments
    num (1,:) double {mustBeNonempty, mustBeFinite}
    den (1,:) double {mustBeNonempty, mustBeFinite}
    t (:,1) double {mustBeNonnegative}
end

n = numel(den) - 1;
if n < 1 || den(1) == 0 || numel(num) > n + 1
    error("stepResponse:improper", "分母は 1 次以上で、分子の次数は分母の次数以下にしてください。")
end
dt = t(2) - t(1);
if t(1) ~= 0 || any(abs(diff(t) - dt) > 1e-9*t(end))
    error("stepResponse:timeGrid", "時刻は 0 から始めて、同じ間隔で並べてください。")
end

% 伝達関数を、n 個の量の 1 階の微分方程式 x' = A x + B u、y = C x + direct u に直す
num = [zeros(1, n + 1 - numel(num)) num]/den(1);
den = den/den(1);
A = [-den(2:end); eye(n - 1, n)];
B = eye(n, 1);
direct = num(1);
C = num(2:end) - direct*den(2:end);

E = expm([A B; zeros(1, n + 1)]*dt);                   % 1 刻み進める行列（入力は 1 のまま）
x = zeros(n, 1);
y = zeros(numel(t), 1);
for k = 1:numel(t)
    y(k) = C*x + direct;
    x = E(1:n, 1:n)*x + E(1:n, end);
end

m = struct("final", NaN, "overshoot", NaN, "settling", NaN);
if all(real(roots(den)) < 0)
    m.final = num(end)/den(end);
    m.overshoot = 100*max(max(y/m.final) - 1, 0);
    last = find(abs(y - m.final) > 0.02*abs(m.final), 1, "last");
    if isempty(last)
        m.settling = 0;
    elseif last < numel(t)
        m.settling = t(last + 1);
    end
end
end
