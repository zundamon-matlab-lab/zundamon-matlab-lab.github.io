% 分圧と RC 回路をまとめて確かめる（説明用の例）
% ずんだもんmatlab研究室 39本目「分圧とRC回路」
Vin = 5;  R1 = 12e3;  R2 = 20e3;  Rin = 1e6;
Rp = R2*Rin/(R2 + Rin);
Vout = Vin*Rp/(R1 + Rp)
R = 10e3;  C = 10e-6;  tau = R*C;
t = (0:0.001:0.5)';
v1 = 5*(1 - exp(-t/tau));
f = @(t, v) (5 - v)/(R*C);
[to, vo] = ode45(f, [0 0.5], 0);
plot(t, v1, to, vo, 'o')
max(abs(vo - 5*(1 - exp(-to/tau))))
