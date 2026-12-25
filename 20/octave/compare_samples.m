% 3つの試料をまとめて計算する（説明用の例）
% ずんだもんmatlab研究室 20本目「関数ファイルを作る」
names = {'A', 'B', 'C'};
data = {[10.2 9.8 10.5], ...
        [12.1 12.6 11.9 12.4], ...
        [11.0 11.3 10.8 11.1 11.2]};
for k = 1:numel(data)
    [m, s, se] = spread_stats(data{k});
    fprintf('%s: m = %.2f, s = %.2f, se = %.2f (n = %d)\n', ...
            names{k}, m, s, se, numel(data{k}));
end
