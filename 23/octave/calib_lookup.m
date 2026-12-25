% 校正表で、電圧を温度に読みかえる（説明用の例）
% ずんだもんmatlab研究室 23本目「表の間の値を補間で求める」
% T：温度 [℃]、V：電圧 [mV]
T = [0 20 40 60 80 100];
V = [0.00 0.80 1.63 2.49 3.38 4.30];
% 測った電圧を温度に（表の外は NaN）
Vmeas = [0.45 1.20 2.00 2.95 3.90];
Test = interp1(V, T, Vmeas, 'linear', NaN);
fprintf('%.2f ', Test); fprintf('\n');
if any(isnan(Test))
    warning('校正表の範囲外があります')
end
