function [window, T] = chooseWindow(Fs, keepHz, keepRatio, removeHz)
%CHOOSEWINDOW 移動平均の窓の幅を、残したい波と消したい波から決める
%   window = chooseWindow(Fs, keepHz, keepRatio) は、keepHz までの波の振幅を keepRatio 倍以上
%   残せる、いちばん広い窓（点の数）を返す。たとえば keepRatio=0.98 なら、弱まるのは 2% まで。
%   window = chooseWindow(Fs, keepHz, keepRatio, removeHz) は、その範囲の中で、
%   removeHz の波の周期の整数倍（四捨五入）になる、いちばん広い窓を選ぶ。
%   [window, T] = chooseWindow(...) の T は、くらべた窓の表（点の数・秒・残る割合）。
%
% ずんだもんmatlab研究室 11本目「測定データのノイズを減らす」（説明用の例）
arguments
    Fs (1,1) double {mustBePositive}
    keepHz (1,1) double {mustBePositive}
    keepRatio (1,1) double {mustBeGreaterThan(keepRatio, 0.5), mustBeLessThan(keepRatio, 1)} = 0.98
    removeHz double {mustBeScalarOrEmpty, mustBePositive} = []
end

if keepHz >= Fs/2
    error("chooseWindow:tooFast", "%g Hz の波は、1 秒に %g 回の記録ではわかりません。", keepHz, Fs)
end
candidates = 1:ceil(Fs/keepHz);                          % 1 周期ぶんより広い窓は使わない
gain = arrayfun(@(k) movingAverageGain(keepHz, k, Fs), candidates);
widest = find(gain < keepRatio, 1) - 1;

if isempty(removeHz)
    window = widest;
    T = table(window, window/Fs, gain(window), VariableNames=["window" "seconds" "keep"]);
    return
end
options = unique(round((1:floor(widest*removeHz/Fs + 0.5))*Fs/removeHz));
options = options(options <= widest & options >= 1);
if isempty(options)
    error("chooseWindow:impossible", ...
        "%g Hz を %g%% 残せる窓は %d 点までで、%g Hz の 1 周期（%.3g 点）に足りません。ノッチなど、別の方法が要ります。", ...
        keepHz, 100*keepRatio, widest, removeHz, Fs/removeHz)
end
remain = arrayfun(@(k) movingAverageGain(removeHz, k, Fs), options);
T = table(options', options'/Fs, gain(options)', remain', VariableNames=["window" "seconds" "keep" "remove"]);
window = options(end);
end
