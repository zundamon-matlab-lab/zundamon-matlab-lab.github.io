% butter でバンドストップフィルターを作り、50 Hz 付近と 150 Hz 付近だけを止める（説明用の例）
% ずんだもんmatlab研究室 36本目「測定データの50 Hzの電源ノイズを取り除く」
% Signal Processing Toolbox が要る。GNU Octave の signal パッケージでは確かめたが、MATLAB では確かめていない。
make_signal                     % t・s・x を作る
rmse = @(y) sqrt(mean((y - s).^2));  % 本当の信号とのずれ（RMSE）
[bs, as] = butter(2, [48 52]/(Fs/2), 'stop');      % 48〜52 Hz を止める（できるのは 4 次）
20*log10(abs(freqz(bs, as, [3 48 50 52 150], Fs)))  % 1 回通したときの dB
y50 = filtfilt(bs, as, x);
[bs3, as3] = butter(2, [148 152]/(Fs/2), 'stop');  % 148〜152 Hz を止める
y = filtfilt(bs3, as3, y50);    % 2 つのフィルターを順にかける
[rmse(x) rmse(y50) rmse(y)]
figure; plot(t, x, t, y)
xlabel('時間 [s]'); legend('かける前', 'かけた後')
% かけた後の FFT で、50 Hz の山が消えたか確かめる
N = numel(y);
P1 = abs(fft(y)/N);  P1 = P1(1:N/2+1);  P1(2:end-1) = 2*P1(2:end-1);
k = round([3 50 150]/(Fs/N)) + 1;   % 3・50・150 Hz が何番目か
P1(k)'                          % 3・50・150 Hz の振幅
