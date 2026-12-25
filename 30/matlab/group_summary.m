% CSV を table で読み込み、groupsummary で条件ごとの平均を出す（MATLAB 用。説明用の例）
% ずんだもんmatlab研究室 30本目「条件ごとに平均を出す」
% GNU Octave の標準の機能には table と groupsummary がないので、このファイルは MATLAB で実行する
tbl = readtable('data.csv');                       % 列：Temperature、Voltage
groupsummary(tbl, 'Temperature', 'mean', 'Voltage')
