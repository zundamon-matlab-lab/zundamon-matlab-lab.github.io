% 校正表の間の値を interp1 で求める：動画の手順を上から順に（説明用の例）
% ずんだもんmatlab研究室 23本目「表の間の値を補間で求める」

%% 1. 校正表の例
T = [0 20 40 60 80 100];               % 温度 [℃]
V = [0.00 0.80 1.63 2.49 3.38 4.30];   % 電圧 [mV]

%% 2. 直線でつなぐ（線形補間）
interp1(T, V, 25)

%% 3. まとめて読む
interp1(T, V, [25 50 75])

%% 4. 逆に読む（電圧から温度を求める）
interp1(V, T, 2.00)

%% 5. 表の外（指定しないと MATLAB は NaN、GNU Octave は NA）
interp1(T, V, 120)
interp1(T, V, 120, 'linear', 'extrap')

%% 6. なめらかにつなぐ（spline）
interp1(T, V, 25, 'spline')

%% 7. 行き過ぎに気をつける（spline と pchip）
x = 1:6;
y = [0 0 0 1 1 1];
xq = 1:0.01:6;
ys = interp1(x, y, xq, 'spline');
yp = interp1(x, y, xq, 'pchip');
[min(ys) max(ys)]
[min(yp) max(yp)]
plot(x, y, 'o', xq, ys, xq, yp)
legend('表の点', 'spline', 'pchip')
interp1(T, V, 120, 'pchip', NaN)   % 表の外は NaN にする
