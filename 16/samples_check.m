% 実験ごとに、試料名・温度・測った値をまとめる（説明用の例）
% ずんだもんmatlab研究室 16本目「構造体とセル配列」
s = struct();
s(1).name = 'A';
s(1).temp = 25;                 % 温度 [℃]
s(1).data = [10.2 9.8 10.5];
s(2).name = 'B';
s(2).temp = 40;
s(2).data = [12.1 12.6 11.9 12.4];
% 実験ごとの平均
for k = 1:numel(s)
    fprintf('%s: %.2f\n', s(k).name, mean(s(k).data));
end
% 温度を並べて取り出す
temps = [s.temp]
% 保存する（Octave で MATLAB でも読める形式にするなら save('-v7', 'results.mat', 's')）
save('results.mat', 's')
