% 移動平均・ローパス・バンドストップを、同じ信号でくらべる（説明用の例）
% ずんだもんmatlab研究室 36本目「測定データの50 Hzの電源ノイズを取り除く」
% Signal Processing Toolbox が要る。GNU Octave の signal パッケージでは確かめたが、MATLAB では確かめていない。
make_signal                     % t・s・x を作る
[b, a] = butter(4, 20/(Fs/2));                     % ローパス（4 次、20 Hz）
[bs, as] = butter(2, [48 52]/(Fs/2), 'stop');      % バンドストップ（48〜52 Hz）
[bs3, as3] = butter(2, [148 152]/(Fs/2), 'stop');  % バンドストップ（148〜152 Hz）
f1 = @(z) movmean(z, 20);                          % 移動平均（20 点）
f2 = @(z) filtfilt(b, a, z);                       % ローパス
f3 = @(z) filtfilt(bs3, as3, filtfilt(bs, as, z)); % バンドストップ 2 つ
% 1. 測った信号にかけて、本当の信号とのずれ（RMSE）と 50 Hz の振幅を見る
Y = [f1(x) f2(x) f3(x)];        % 列が、移動平均・ローパス・バンドストップ
RMSE = sqrt(mean((Y - s).^2))
P = 2*abs(fft(Y))/numel(t);     % 振幅スペクトル（0 Hz 以外の所）
A50 = P(round(50/(Fs/numel(t))) + 1, :)   % 50 Hz の振幅
% 2. 段差だけの信号にかけて、10% → 90% に上がるまでの時間を見る
st = 0.5*(t >= 1);
S = [f1(st) f2(st) f3(st)];
rise = zeros(1, 3);
for i = 1:3
    rise(i) = t(find(S(:, i) >= 0.45, 1)) - t(find(S(:, i) >= 0.05, 1));
end
rise*1000                       % [ms]（0 は 1 ms の記録の間隔より短いということ）
% 3. 細かいばらつきのない信号にかけて、段差のまわりの形の変わり方を見る
x0 = s + 0.8*sin(2*pi*50*t + 0.3) + 0.2*sin(2*pi*150*t + 1.1);
Y0 = [f1(x0) f2(x0) f3(x0)];
near = t >= 0.95 & t <= 1.06;   % 段差のまわり
max(abs(Y0(near, :) - s(near))) % 本当の信号とのいちばん大きい差
figure; plot(t, Y0, t, s, 'k--'); xlim([0.95 1.06])
xlabel('時間 [s]'); legend('移動平均', 'ローパス', 'バンドストップ', '本当の信号')
