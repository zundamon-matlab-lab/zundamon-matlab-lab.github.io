% CSV を table で読み込み、列の名前で行ごと並べる（MATLAB 用。説明用の例）
% ずんだもんmatlab研究室 29本目「sort で並べ替える」
% GNU Octave には table がないので、このファイルは MATLAB で実行する
tbl = readtable('samples.csv');          % 列：name、temp、strength
sortrows(tbl, 'strength', 'descend')     % 強い順（列の名前で書ける）
