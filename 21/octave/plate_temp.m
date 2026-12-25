% 板の温度の分布を計算して描く（説明用の式）
% ずんだもんmatlab研究室 21本目「2次元のデータをグラフに」
x = 0:0.01:1;          % 横の位置 [m]
y = 0:0.01:0.6;        % 縦の位置 [m]
[X, Y] = meshgrid(x, y);
T = 20 + 60 * exp(-((X - 0.4).^2 ...
    + (Y - 0.3).^2) / 0.02);     % 温度 [℃]
% 一番熱い格子点
[Tmax, i] = max(T(:));
fprintf('max %.1f C at x = %.2f, y = %.2f\n', Tmax, X(i), Y(i));
% 50 ℃以上の格子点の割合
r = sum(T(:) >= 50) / numel(T);
fprintf('50 C or more: %.1f %%\n', r * 100);
% 左：立体、右：等高線
figure
subplot(1, 2, 1)
surf(X, Y, T)
xlabel('x [m]'); ylabel('y [m]'); zlabel('温度 [℃]')
colorbar
subplot(1, 2, 2)
contour(X, Y, T, 30:10:70)
axis equal
xlabel('x [m]'); ylabel('y [m]')
colorbar
