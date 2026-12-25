% 移動平均で電源のノイズを消す：50 Hz の 1 周期ぶん（20 点）で平均する（説明用の例）
% ずんだもんmatlab研究室 36本目「測定データの50 Hzの電源ノイズを取り除く」
make_signal                     % t・s・x を作る
rmse = @(y) sqrt(mean((y - s).^2));  % 本当の信号とのずれ（RMSE）
y1 = movmean(x, 20);            % 1 周期 20 ms × 1 秒に 1000 回 = 20 点（端では窓が短くなる）
[rmse(x) rmse(y1)]              % かける前・かけた後
figure; plot(t, x, t, y1, t, s)
xlabel('時間 [s]'); legend('測った信号', '移動平均（20 点）', '本当の信号')
figure; plot(t, y1, t, s); xlim([0.95 1.06])   % 段差がなまる
xlabel('時間 [s]'); legend('移動平均（20 点）', '本当の信号')
% 西日本の 60 Hz だと、1 周期は 1000/60 = 16.7 点で、整数にならない
x60 = s + 0.8*sin(2*pi*60*t + 0.3) + 0.05*randn(size(t));
[rmse(movmean(x60, 20)) rmse(movmean(x60, 17)) rmse(movmean(x60, 50))]   % 20・17・50 点
