% 時間の刻み dt を大きくしすぎると、陽解法の計算が壊れる（説明用の例）
% ずんだもんmatlab研究室 38本目「熱の伝わり方を差分法で」
L = 0.1;  a = 1e-4;  N = 21;
dx = L/(N-1);  x = (0:dx:L)';
dt = 0.15;  r = a*dt/dx^2        % r = 0.6（0.5 を超えている）
T = 20*ones(N, 1);  T(1) = 100;
T2 = zeros(1, 40);               % 2 番目の点の温度
for k = 1:40                     % 0.15 秒 × 40 回 = 6 秒
    T(2:end-1) = T(2:end-1) + r*(T(1:end-2) - 2*T(2:end-1) + T(3:end));
    T2(k) = T(2);
    if k == 20, T3 = T; end      % 3 秒後の温度を取っておく
end
T2(1:3)                          % 上がったり下がったりする
[max(T3) min(T3)]                % 3 秒後のいちばん高い・低い温度
max(abs(T))                      % 6 秒後
figure; plot(x*100, T3, 'o-')
xlabel('場所 [cm]'); ylabel('温度 [℃]')
% r = 0.5（dt 0.125 秒）と r = 0.52（dt 0.13 秒）で、約 30 秒計算してくらべる
for dt = [0.125 0.13]
    r = a*dt/dx^2;
    T = 20*ones(N, 1);  T(1) = 100;
    for k = 1:round(30/dt)
        T(2:end-1) = T(2:end-1) + r*(T(1:end-2) - 2*T(2:end-1) + T(3:end));
    end
    fprintf('r = %.2f：%.2f 秒後のいちばん大きい温度の大きさ %.4g ℃\n', r, k*dt, max(abs(T)));
end
