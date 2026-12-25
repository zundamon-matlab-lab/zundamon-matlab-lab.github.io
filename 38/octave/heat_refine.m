% 点の数を 11・21・41 にして、60 秒後の真ん中の温度を答えとくらべる（r は 0.4 にそろえる。説明用の例）
% ずんだもんmatlab研究室 38本目「熱の伝わり方を差分法で」
L = 0.1;  a = 1e-4;  t1 = 60;
n = 1:400;                       % 級数の項の数
Tex = 100 - 80*0.5 - sum(160./(n*pi) .* sin(n*pi*0.5) .* exp(-a*(n*pi/L).^2*t1));   % 真ん中（x = L/2）の答え
for N = [11 21 41]
    dx = L/(N-1);
    dt = 0.4*dx^2/a;             % r = 0.4 になる dt
    r = a*dt/dx^2;
    T = 20*ones(N, 1);  T(1) = 100;
    for k = 1:round(t1/dt)
        T(2:end-1) = T(2:end-1) + r*(T(1:end-2) - 2*T(2:end-1) + T(3:end));
    end
    fprintf('点 %2d 個（dx %.2f cm、dt %.3f 秒）：答えとのずれ %.4f ℃\n', N, dx*100, dt, abs(T((N+1)/2) - Tex));
end
