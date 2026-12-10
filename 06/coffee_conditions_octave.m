% coffee_conditions.m と同じことを、GNU Octave で試す形（説明用の例）
% ずんだもんmatlab研究室 6本目「条件でデータを探す」
% Octave には readtable がないので、csvread で数の行列として読む。
% 「1, 0」は 1行目の見出しを飛ばす指定（行と列は 0 から数える）。列は名前ではなく番号で取り出す。
D = csvread('coffee.csv', 1, 0);
t = D(:,1);                  % 時間の列（T.time のかわり）
temp = D(:,2);               % 温度の列（T.temp のかわり）
temp <= 60                   % → 0 0 0 1 1 1 1
sum(temp <= 60)              % → 4
temp(temp <= 60)             % → 51 45 40 36
t(temp <= 60)                % → 15 20 25 30
find(temp <= 60)             % → 4 5 6 7
k = find(temp <= 60, 1);
t(k)                         % → 15
t(temp > 40 & temp <= 60)    % → 15 20
t(temp >= 70 | temp <= 40)   % → 0 5 25 30
D(temp <= 60, :)             % 条件に合う行（表ではなく数の行列）
