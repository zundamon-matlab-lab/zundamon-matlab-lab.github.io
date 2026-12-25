% 棒の熱伝導（陽解法）：両端を 100 ℃・20 ℃に保ち、1 秒ごとの温度をためて描く（説明用の例）
% ずんだもんmatlab研究室 38本目「熱の伝わり方を差分法で」
L = 0.1;  a = 1e-4;              % 長さ [m]、熱拡散率 [m^2/s]
N = 21;  dt = 0.1;  tend = 120;  % 点の数、時間の刻み [s]、計算する時間 [s]
dx = L/(N-1);  x = (0:dx:L)';
r = a*dt/dx^2                    % 0.4
if r > 0.5, error('r = %.2f：dt を小さくする', r); end
T = 20*ones(N, 1);  T(1) = 100;  T(end) = 20;
nsave = round(1/dt);             % 1 秒ごとにためる（dt は 1/dt が整数になる値に）
Thist = zeros(N, tend + 1);  Thist(:, 1) = T;
for k = 1:round(tend/dt)
    Told = T;
    T(2:end-1) = Told(2:end-1) + r*(Told(1:end-2) ...
                 - 2*Told(2:end-1) + Told(3:end));
    if mod(k, nsave) == 0, Thist(:, k/nsave + 1) = T; end
end
figure; plot(x*100, Thist(:, [11 31 61 121]))   % 10・30・60・120 秒（横軸は cm）
xlabel('場所 [cm]'); ylabel('温度 [℃]'); legend('10 秒', '30 秒', '60 秒', '120 秒')
figure; imagesc(x*100, 0:tend, Thist.'); axis xy; colorbar
xlabel('場所 [cm]'); ylabel('時間 [s]')
Thist(11, [11 31 61])            % 真ん中（5 cm）の 10・30・60 秒の温度
