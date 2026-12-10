% 今のフォルダーの CSV ファイルを dir で集めて、名前から温度と回数を読み取る（説明用の例）
% ずんだもんmatlab研究室 31本目「ファイル名から条件を読む」
files = dir('*.csv');       % 今のフォルダーの CSV ファイルを探す（8本目）
names = {files.name};       % 名前だけを集めたセル配列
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
[~, idx] = sort(T);         % 温度の低い順に（読めなかったファイルの NaN は最後）
for i = idx
    fprintf('%s：%g ℃、%g 回目\n', names{i}, T(i), R(i));
end
