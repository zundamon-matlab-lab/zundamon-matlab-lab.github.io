% 条件ごとに平均と標準偏差を出す（説明用の例）
% ずんだもんmatlab研究室 30本目「条件ごとに平均を出す」
T = [40 20 60 20 60 40 20 40 60];          % 温度 [℃]
v = [2.0 1.0 3.2 1.2 2.9 2.3 1.1 2.1 3.0];  % 電圧 [V]
[g, ~, k] = unique(T);
m = accumarray(k(:), v(:), [], @mean);
s = accumarray(k(:), v(:), [], @std);
n = accumarray(k(:), 1);
se = s ./ sqrt(n);
errorbar(g, m, s, 'o-')
xlabel('温度 [℃]')
ylabel('平均電圧 [V]')
title('平均 ± 標準偏差')
