% 測った信号から、電源のノイズ（50 Hz とその高調波）だけを止める（説明用の例）
% ずんだもんmatlab研究室 36本目「測定データの50 Hzの電源ノイズを取り除く」
% Signal Processing Toolbox が要る。GNU Octave の signal パッケージでは確かめたが、MATLAB では確かめていない。
% 等間隔の時刻 t [s] と、同じ長さの測った信号 x（縦 1 列）を用意する。
make_signal                     % ここでは説明用の信号を作る（自分のデータは、ここで t と x を読み込む）
Fs = 1/median(diff(t));         % 1 秒に何回記録したか
fp = 50;                        % 電源の周波数（例：西日本は 60）
w = 2;                          % 止める幅の半分 [Hz]
y = x;                          % 元の x は残しておく
for k = [1 3]                   % この例の高調波。実際は FFT で確かめる
    band = k*fp + [-w w];
    [bs, as] = butter(2, band/(Fs/2), 'stop');
    y = filtfilt(bs, as, y);
end
figure; plot(t, x, t, y)
xlabel('時間 [s]'); legend('かける前', 'かけた後')
% かける前とかけた後を FFT で確かめる（片側の振幅スペクトル）
N = numel(x);
f = Fs*(0:N/2)'/N;
Px = abs(fft(x)/N);  Px = Px(1:N/2+1);  Px(2:end-1) = 2*Px(2:end-1);
Py = abs(fft(y)/N);  Py = Py(1:N/2+1);  Py(2:end-1) = 2*Py(2:end-1);
figure; plot(f, Px, f, Py); xlim([0 200])
xlabel('周波数 [Hz]'); ylabel('振幅'); legend('かける前', 'かけた後')
idx = round([3 fp 3*fp]/(Fs/N)) + 1;   % 3 Hz・fp・3fp が何番目か
[Px(idx) Py(idx)]               % 行：3 Hz・50 Hz・150 Hz、列：かける前・かけた後
