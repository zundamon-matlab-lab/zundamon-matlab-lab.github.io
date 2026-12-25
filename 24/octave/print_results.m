% 試料ごとの結果を表で表示（説明用の例）
% ずんだもんmatlab研究室 24本目「fprintf と sprintf」
names = {'A', 'B', 'C'};
m = [10.17 12.25 11.08];   % 平均
n = [3 4 5];               % 回数
fprintf('%-4s %7s %3s\n', 'name', 'mean', 'n');
for k = 1:numel(names)
    fprintf('%-4s %7.2f %3d\n', names{k}, m(k), n(k));
end
% 保存用のファイル名（表示だけ）
for k = 1:numel(names)
    fn = sprintf('res_%02d_%s.csv', k, names{k});
    disp(fullfile('results', fn))
end
