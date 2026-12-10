% 試料の名前・温度・測った値を、構造体とセル配列にまとめる（説明用の例）
% ずんだもんmatlab研究室 16本目「構造体とセル配列」
% 構造体：名前のついた引き出し（フィールド）にデータを入れる
s = struct();
s.name = 'A';
s.temp = 25;                    % 温度 [℃]
s.data = [10.2 9.8 10.5];       % 測った値
s
s.temp
mean(s.data)
fieldnames(s)
% 構造体の配列：2番目の実験（試料 B）を足す
s(2).name = 'B';
s(2).temp = 40;
s(2).data = [12.1 12.6 11.9 12.4];
for k = 1:numel(s)
    fprintf('%s: %.2f\n', s(k).name, mean(s(k).data));
end
% 温度だけを並べる
s.temp                          % 1つずつ別々に返る
temps = [s.temp]                % 角かっこで横につなぐと、1つの並びになる
[s.data]                        % A と B の測った値 7 個が1本につながってしまう
% セル配列：番号のついた箱の並び
c = {'A', 25, [10.2 9.8 10.5]}
c(2)                            % 2番目の箱（1×1 のセル配列）
c{2}                            % 箱の中身の 25
% c(2) + 1 はエラーになる
c{2} + 1                        % 26
c{3}
c{3}(2)                         % 3番目の箱の中身の、2番目
% 長さの違う名前を並べる
names = {'glass', 'mug', 'stainless'};
names{3}
% 保存して、あとで読み込む
save('results.mat', 's')        % Octave で MATLAB でも読める形式にするなら save('-v7', 'results.mat', 's')
saved = load('results.mat');
saved.s(2).name
