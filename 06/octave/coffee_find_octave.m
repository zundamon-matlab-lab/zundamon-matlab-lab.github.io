% coffee_find.m と同じことを、GNU Octave で試す形（説明用の例）
% ずんだもんmatlab研究室 6本目「条件でデータを探す」
% Octave には readtable がないので、csvread で読み、列は番号で取り出す（2列目 open、3列目 lid）
D = csvread('coffee2.csv', 1, 0);
t = D(:,1);
% 何度以下を探すか
limit = 60;
% ふたなし（2列目）
k = find(D(:,2) <= limit, 1);
t(k)
% ふたあり（3列目）
k = find(D(:,3) <= limit, 1);
t(k)
