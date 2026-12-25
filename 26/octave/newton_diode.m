% ダイオード回路の電圧をニュートン法で（説明用の例）
% ずんだもんmatlab研究室 26本目「while で収束するまで繰り返す」
Is = 1e-12;  Vt = 0.02585;  R = 1000;  Vs = 5;
h = @(V) (Vs - V) / R - Is * (exp(V / Vt) - 1);
dh = @(V) -1 / R - Is / Vt * exp(V / Vt);
V = 0.6;       % 始める値 [V]
tol = 1e-10;   % 許すずれ
nmax = 50;     % 上限の回数
dV = 1;  n = 0;
while abs(dV) > tol && n < nmax
    dV = h(V) / dh(V);
    V = V - dV;
    n = n + 1;
end
if abs(dV) <= tol
    fprintf('V = %.4f V（%d 回）\n', V, n);
else
    fprintf('%d 回で収束しなかった\n', n);
end
