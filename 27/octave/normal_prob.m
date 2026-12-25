% 正規分布の確率を integral で求める（説明用の例）
% ずんだもんmatlab研究室 27本目「式を integral で積分する」
phi = @(z) exp(-z.^2 / 2) / sqrt(2*pi);   % 平均 0、標準偏差 1 の正規分布
integral(phi, -1, 1)           % 0.6827
integral(phi, -2, 2)           % 0.9545
integral(phi, -3, 3)           % 0.9973
integral(phi, -Inf, Inf)       % 1.0000（山の下の面積の全部）
mu = 5;  sigma = 0.02;         % 平均 5 V、標準偏差 0.02 V
g = @(v) exp(-(v - mu).^2 / (2*sigma^2)) / (sigma*sqrt(2*pi));
integral(g, 4.98, 5.02)        % 0.6827（平均 ± 標準偏差の間）
integral(g, 5.05, Inf)         % 0.0062（5.05 V より大きくなる確率）
