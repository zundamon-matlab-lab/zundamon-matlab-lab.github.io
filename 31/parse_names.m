% ファイル名から温度と回数を読み取る（説明用の例）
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
for i = 1:numel(names)
    fprintf('%s：%g ℃、%g 回目\n', names{i}, T(i), R(i));
end
