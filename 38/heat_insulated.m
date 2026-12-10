% 右の端を断熱にする（熱が出ていかない）：左の端は 100 ℃に保つ（説明用の例）
% ずんだもんmatlab研究室 38本目「熱の伝わり方を差分法で」
L = 0.1;  a = 1e-4;              % 長さ [m]、熱拡散率 [m^2/s]
N = 21;  dt = 0.1;  tend = 600;  % 点の数、時間の刻み [s]、計算する時間 [s]
dx = L/(N-1);  x = (0:dx:L)';
r = a*dt/dx^2;
T = 20*ones(N, 1);  T(1) = 100;
nsave = round(1/dt);             % 1 秒ごとにためる
Thist = zeros(N, tend + 1);  Thist(:, 1) = T;
Tr = zeros(1, round(tend/dt));   % 右の端の温度（0.1 秒ごと）
for k = 1:round(tend/dt)
    Told = T;                    % 前の時刻の温度を残す
    T(2:end-1) = Told(2:end-1) + r*(Told(1:end-2) ...
                 - 2*Told(2:end-1) + Told(3:end));
    T(end) = Told(end) + r*(2*Told(end-1) - 2*Told(end));   % 右の端（見えない点 ＝ 左どなり）
    if mod(k, nsave) == 0, Thist(:, k/nsave + 1) = T; end
    Tr(k) = T(end);
end
Thist(end, [11 31 61])           % 右の端の 10・30・60 秒の温度
t60 = dt*find(Tr >= 60, 1)       % 右の端が 60 ℃以上になる時刻 [s]
t90 = dt*find(Tr >= 90, 1)       % 90 ℃以上になる時刻 [s]
figure; plot(x*100, Thist(:, [11 31 61 121 301 601]))
xlabel('場所 [cm]'); ylabel('温度 [℃]'); legend('10 秒', '30 秒', '60 秒', '120 秒', '300 秒', '600 秒')
figure; imagesc(x*100, 0:tend, Thist.'); axis xy; colorbar
xlabel('場所 [cm]'); ylabel('時間 [s]')
