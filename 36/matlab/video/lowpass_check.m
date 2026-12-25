% butter でローパスフィルター（4 次、20 Hz）を作り、filter と filtfilt でかける（説明用の例）
% ずんだもんmatlab研究室 36本目「測定データの50 Hzの電源ノイズを取り除く」
% Signal Processing Toolbox が要る。GNU Octave の signal パッケージでは確かめたが、MATLAB では確かめていない。
make_signal                     % t・s・x を作る
rmse = @(y) sqrt(mean((y - s).^2));  % 本当の信号とのずれ（RMSE）
[b, a] = butter(4, 20/(Fs/2));  % 周波数は Fs/2 で割った 0〜1 の数で渡す
h = freqz(b, a, [3 20 50 150], Fs);
20*log10(abs(h))                % 1 回通したときの dB（3・20・50・150 Hz）
yf = filter(b, a, x);           % 今と過去の点だけで計算 → 遅れる
yff = filtfilt(b, a, x);        % 前から 1 回 ＋ 後ろから 1 回 → 遅れない
[rmse(x) rmse(yf) rmse(yff)]
delay3 = -angle(h(1)) / (2*pi*3)    % filter の 3 Hz での遅れ [s]
figure; plot(t, yf, t, yff, t, s)
xlabel('時間 [s]'); legend('filter（遅れる）', 'filtfilt（遅れない）', '本当の信号')
max(abs(yff(1:10) - s(1:10)))   % 最初の 10 点は、端のずれが残る
