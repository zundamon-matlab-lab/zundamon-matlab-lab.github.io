% 名前（文字）を sort で並べる（説明用の例）
% ずんだもんmatlab研究室 29本目「sort で並べ替える」
sort({'C', 'A', 'B'})                 % A B C
sort({'run1', 'run2', 'run10'})       % run1 run10 run2（文字として1文字ずつくらべる）
sort({'run01', 'run02', 'run10'})     % 桁をそろえると run01 run02 run10
sprintf('run%02d', 2)                 % run02（足りない桁を 0 で埋める）
sprintf('run%03d', 2)                 % run002（100 番まで使うなら3桁に）
sort({'b', 'B', 'a', 'A'})            % 大文字が先：A B a b
