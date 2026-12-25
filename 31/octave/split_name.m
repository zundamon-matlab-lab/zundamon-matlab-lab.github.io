% ファイル名から拡張子を外し、区切りで分けて、文字を数に直す（説明用の例）
% ずんだもんmatlab研究室 31本目「ファイル名から条件を読む」
fn = 'sample_25C_run1.csv';
% 拡張子を外す
[folder, name, ext] = fileparts(fn)   % folder は空、name = 'sample_25C_run1'、ext = '.csv'
% アンダーバーの所で分ける
parts = strsplit(name, '_')           % {'sample'} {'25C'} {'run1'}（セル配列）
parts{2}                              % '25C'（波かっこ：中身の文字）
parts(2)                              % {'25C'}（丸かっこ：セル配列のまま）
s = strrep(parts{2}, 'C', '')         % '25'（C を空っぽの文字に置きかえる）
% 文字と数は違う
'25' + 1                              % 51 54（文字の番号に 1 を足した）
double('25')                          % 50 53（2 は 50 番、5 は 53 番）
x = str2double(s)                     % 25（文字を数に直す）
x + 1                                 % 26
str2double('abc')                     % NaN（数に直せない。エラーにはならない）
% 回数も同じように
str2double(strrep(parts{3}, 'run', ''))   % 1
