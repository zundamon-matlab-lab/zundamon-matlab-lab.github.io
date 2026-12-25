function T = compareSmoothers(methods, window, Fs, keepHz, removeHz, peakSeconds)
%COMPARESMOOTHERS なめらかにする方法を、答えのわかる信号を通して、同じ条件でくらべる
%   T = compareSmoothers(methods, window, Fs, keepHz, removeHz, peakSeconds) は、方法ごとに
%   1 行の表 T を返す。_pct は「通した後 ÷ 通す前」[%]。
%     keep_pct    残したい波（keepHz）の振幅。100 に近いほどよい
%     remove_pct  消したい波（removeHz）の振幅。0 に近いほどよい
%     noise_pct   点ごとにばらばらなノイズの標準偏差。小さいほどよい
%     peak_pct    幅 peakSeconds 秒（半分の高さの所の幅）の、1 つだけの山の高さ
%     spike_pct   1 点だけ飛び出た値の高さ
%     delay_ms    keepHz の波の遅れ [ミリ秒]
%   残したい波と消したい波は、足して一緒に通す。移動中央値の数は、波の混ざり方で変わる。
%
% ずんだもんmatlab研究室 11本目「測定データのノイズを減らす」（説明用の例）
arguments
    methods (1,:) string {mustBeNonempty}
    window (1,1) double {mustBeInteger, mustBePositive}
    Fs (1,1) double {mustBePositive}
    keepHz (1,1) double {mustBePositive}
    removeHz (1,1) double {mustBePositive}
    peakSeconds (1,1) double {mustBePositive}
end

n = ceil(max(200*window, 20*Fs/keepHz));
t = (0:n-1)'/Fs;
use = window + 1:n - window;                             % 両端の、窓が欠ける所は使わない
X = [sin(2*pi*keepHz*t) cos(2*pi*keepHz*t) sin(2*pi*removeHz*t) cos(2*pi*removeHz*t)];
wave  = X(:, 1) + X(:, 3);                               % どちらも振幅 1
noise = randn(RandStream("mt19937ar", Seed=1), n, 1);    % 毎回同じ乱数。ほかの乱数には影響しない
middle = round(n/2);
bump  = exp(-4*log(2)*((t - t(middle))/peakSeconds).^2);
spike = zeros(n, 1);
spike(middle) = 1;

R = nan(numel(methods), 6);
for k = 1:numel(methods)
    pass = @(x) smoothSignal(x, methods(k), window);
    y = pass(wave);
    c = X(use, :)\y(use);                                % 2 つの波の大きさを、最小二乗で読む
    z = pass(noise);
    R(k, :) = [100*hypot(c(1), c(2)), 100*hypot(c(3), c(4)), 100*std(z(use))/std(noise(use)), ...
        100*max(pass(bump)), 100*max(abs(pass(spike))), 1000*atan2(-c(2), c(1))/(2*pi*keepHz)];
end
T = [table(methods', VariableNames="method"), array2table(R, ...
    VariableNames=["keep_pct" "remove_pct" "noise_pct" "peak_pct" "spike_pct" "delay_ms"])];
end
