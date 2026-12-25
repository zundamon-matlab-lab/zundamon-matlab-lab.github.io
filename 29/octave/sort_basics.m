% sort で並べ、idx で名前や条件もいっしょに並べる（説明用の例）
% ずんだもんmatlab研究室 29本目「sort で並べ替える」
x = [312 287 345 298 330];     % 試料 A〜E の強さ [MPa]
sort(x)                        % 小さい順（昇順）
sort(x, 'descend')             % 大きい順（降順）
x                              % 元の x はそのまま
[s, idx] = sort(x, 'descend')  % idx は「元の何番目か」
x(idx)                         % s と同じ
names = {'A', 'B', 'C', 'D', 'E'};   % 試料の名前（セル配列）
names(idx)                     % 強い順の名前：C E A D B
idx(1)                         % 1位の、元の位置は 3
names(idx(1:3))                % 上位3つ：C E A
names(idx(end-1:end))          % 下の2つ：D B
T = [800 750 900 700 850];     % 焼いた温度 [℃]（x と同じ試料の順番）
T(idx)                         % 温度も強い順に：900 850 800 700 750
