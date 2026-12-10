% 名前から読み取った温度の順に、ファイルの名前を並べる（説明用の例）
% ずんだもんmatlab研究室 31本目「ファイル名から条件を読む」
names = {'sample_25C_run1.csv', 'sample_40C_run2.csv', ...
         'sample_60C_run1.csv', 'sample_40C_run1.csv', ...
         'blank_run1.csv'};
T = NaN(1, numel(names));   % 温度 [℃]
R = NaN(1, numel(names));   % 測定番号（何回目か）
for i = 1:numel(names)
    [~, name] = fileparts(names{i});
    tok = regexp(name, '_(\d+)C_run(\d+)$', 'tokens', 'once');
    if ~isempty(tok)
        T(i) = str2double(tok{1});
        R(i) = str2double(tok{2});
    end
end
T, R                        % T = 25 40 60 40 NaN、R = 1 2 1 1 NaN
[Ts, idx] = sort(T);        % 温度を小さい順に（NaN は最後）
names(idx)'                 % 名前も同じ温度順に
% 文字のまま並べると、run1、run10、run2 の順になる（29本目）
sort({'run1', 'run2', 'run10'})
