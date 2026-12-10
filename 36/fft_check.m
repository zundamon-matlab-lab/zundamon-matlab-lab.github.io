% 測った信号を見て、FFT でノイズの周波数を確かめる（説明用の例）
% ずんだもんmatlab研究室 36本目「測定データの50 Hzの電源ノイズを取り除く」
make_signal                     % t・s・x を作る
figure; plot(t, x)
xlabel('時間 [s]'); ylabel('測った信号')
figure; plot(t, x); xlim([0.4 0.5])   % 拡大すると、0.1 秒に 5 回くり返す → 50 Hz
xlabel('時間 [s]')
rmse = @(y) sqrt(mean((y - s).^2));  % 本当の信号とのずれ（RMSE）
rmse(x)                         % かける前のずれ
% FFT（片側の振幅スペクトル。10本目と同じ形）
N = numel(x);
Y = fft(x);
P2 = abs(Y/N);
P1 = P2(1:N/2+1);
P1(2:end-1) = 2*P1(2:end-1);
f = Fs*(0:N/2)/N;               % 0.5 Hz きざみ（2 秒の記録）
figure; plot(f, P1); xlim([0 200])
xlabel('周波数 [Hz]'); ylabel('振幅')
k = round([3 50 150]/(Fs/N)) + 1;   % 3・50・150 Hz が何番目か（0 Hz が 1 番目）
P1(k)'                          % 3・50・150 Hz の山の高さ
