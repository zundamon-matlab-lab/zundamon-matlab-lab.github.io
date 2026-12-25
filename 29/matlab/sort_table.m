% CSV を table で読み込み、列の名前で行ごと並べる（MATLAB 用。説明用の例）
% ずんだもんmatlab研究室 29本目「sort で並べ替える」
% 動画では readtable('samples.csv')。このサイトでは CSV を data フォルダーに入れている
tbl = readtable(fullfile('data', 'samples.csv'));   % 列：name、temp、strength
sortrows(tbl, 'strength', 'descend')                % 強い順（列の名前で書ける）
