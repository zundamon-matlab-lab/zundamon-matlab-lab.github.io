% 測ったデータ（sensor.csv）の周波数を FFT で調べる：GNU Octave 用（説明用の例）
% ずんだもんmatlab研究室 10本目「FFT で周波数を調べる」
% readtable の代わりに、csvread で読む（1, 0：1行目の見出しを飛ばす。2列目が電圧）
A = csvread('sensor.csv', 1, 0);
x = A(:, 2);
Fs = 1000;      % 測ったときのサンプリング周波数 [Hz]
N = numel(x);   % 点の数
x = x - mean(x);   % 揺れだけを見たいとき
% FFT で振幅スペクトルを求める（N が偶数のとき）
Y = fft(x);
P2 = abs(Y/N);
P1 = P2(1:N/2+1);
P1(2:end-1) = 2*P1(2:end-1);
f = Fs/N*(0:N/2);
% グラフに描く
plot(f, P1)
xlabel('周波数 [Hz]')
ylabel('振幅')
% 振幅が 0.3 より大きい点の周波数
idx = find(P1 > 0.3);
f(idx)
