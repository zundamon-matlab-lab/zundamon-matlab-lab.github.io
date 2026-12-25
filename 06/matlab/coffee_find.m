% 何度以下になったのが何分後かを、ふたなし・ふたありで調べる（説明用の例）
% ずんだもんmatlab研究室 6本目「条件でデータを探す」
% データを読み込む
T = readtable('coffee2.csv');
% 何度以下を探すか
limit = 60;
% ふたなし（open）
k = find(T.open <= limit, 1);
T.time(k)
% ふたあり（lid）
k = find(T.lid <= limit, 1);
T.time(k)
