% CSV を読み込んで、計算してグラフにする（説明用の例）
% ずんだもんmatlab研究室 5本目「データを読み込んでグラフに」
% 動画の前半でコマンドウィンドウに1行ずつ打ったものを、順に並べた
pwd                          % 現在のフォルダーの場所
ls                           % 現在のフォルダーの中のファイル
T = readtable('coffee.csv')  % 1行目の見出しが列の名前になる（7×2 table）
T.temp                       % 温度の列を取り出す
T.time                       % 時間の列を取り出す
T.temp(1)                    % 最初の温度 → 90
T.temp(end)                  % 最後の温度 → 36
sum(T.temp)                  % 全部足す → 396
numel(T.temp)                % 個数 → 7
sum(T.temp) / numel(T.temp)  % 平均 → 56.5714
mean(T.temp)                 % 平均（同じ答え）
max(T.temp)                  % 最大 → 90
min(T.temp)                  % 最小 → 36
diff(T.temp)                 % 隣どうしの差（後ろ − 前）→ 6個
plot(T.time, T.temp, '-o')   % 横軸：時間　縦軸：温度　線と丸い印
xlabel('時間 [分]')
ylabel('温度 [℃]')
title('コーヒーの冷め方')
grid on
