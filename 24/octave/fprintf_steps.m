% fprintf と sprintf：動画の手順を上から順に（説明用の例）
% ずんだもんmatlab研究室 24本目「fprintf と sprintf」

%% 1. disp だと困ること
T = 25.4567;
disp(T)

%% 2. fprintf の基本
fprintf('temp = %.2f C\n', T)
fprintf('%f\n', T)
fprintf('%.0f%%\n', 50)

%% 3. いろいろな書式
fprintf('%d times\n', 3)
fprintf('%d times\n', round(2.5))   % 3 times
fprintf('sample %s\n', 'A')
fprintf('%.3e\n', 0.000123)

%% 4. 幅をそろえる
fprintf('[%8.2f]\n', T)
fprintf('[%-8.2f]\n', T)
fprintf('[%-6s]\n', 'A')

%% 5. 並びを渡すと、書式がくり返される
x = [10.17 12.25 11.08];   % 3つの試料の平均
fprintf('%.2f\n', x)
k = 1:3;
fprintf('%d: %.2f\n', [k; x])
fprintf('%d: %.2f\n', k, x)    % 組がずれる例

%% 6. sprintf で文字を作る
name = sprintf('sample_%02d.csv', 3);
disp(name)
p = fullfile('data', name)

%% 7. グラフの題名にも使う
caption = sprintf('sample %s (%.1f C)', 'A', T);
plot(1:3, x, 'o')
title(caption)
