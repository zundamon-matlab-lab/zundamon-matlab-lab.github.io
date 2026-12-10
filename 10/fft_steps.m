% 信号を作って、fft で周波数を1つずつ調べる（説明用の例）
% ずんだもんmatlab研究室 10本目「FFT で周波数を調べる」
% 信号を作る（5 Hz・振幅 1 の波 ＋ 50 Hz・振幅 0.5 の波）
Fs = 1000;      % サンプリング周波数（1秒に何回測るか）
N = 1000;       % 点の数
t = (0:N-1)/Fs;
x = sin(2*pi*5*t) + 0.5*sin(2*pi*50*t);
figure
plot(t, x)
xlim([0 0.4])
% fft で調べる（Y(1) が 0 Hz で、1 Hz ずつ上がる。Y(6) が 5 Hz、Y(51) が 50 Hz）
Y = fft(x);
abs(Y(6))
abs(Y(51))
fAll = (0:N-1)*Fs/N;
figure
plot(fAll, abs(Y))
% 高さを振幅にそろえる（片側の振幅スペクトル）
P2 = abs(Y/N);
P1 = P2(1:N/2+1);
P1(2:end-1) = 2*P1(2:end-1);
f = Fs/N*(0:N/2);
figure
plot(f, P1)
xlabel('周波数 [Hz]')
ylabel('振幅')
xlim([0 100])
% ピークを数で読む
[m, k] = max(P1)
f(k)
idx = find(P1 > 0.3)
f(idx)
