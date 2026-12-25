function T = read_csv(fn)
% 見出しつきの CSV を読んで、列を見出しの名前で取り出せる形（構造体）にする（readtable のかわり。GNU Octave でも動く）
% ずんだもんmatlab研究室 35本目「DCモーターの速度制御を要求仕様から論文の図まで」
% 例：T = read_csv('data/step_12V.csv');  T.t、T.w のように取り出せる（readtable の表と同じ書き方）
fid = fopen(fn, 'r');
if fid < 0
    error('%s が見つかりません（現在のフォルダーを確かめてください）', fn);
end
head = strsplit(strtrim(fgetl(fid)), ',');
fclose(fid);
a = dlmread(fn, ',', 1, 0);
for k = 1:numel(head)
    T.(head{k}) = a(:, k);
end
end
