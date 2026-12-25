function [window, T] = chooseDerivativeWindow(t, x, windows)
%CHOOSEDERIVATIVEWINDOW 微分に使う窓の幅を、データだけから選ぶ
%   [window, T] = chooseDerivativeWindow(t, x, windows) は、候補 windows の中から、
%   傾きの誤差がいちばん小さくなりそうな幅を選ぶ。T はくらべた表で、
%     noise  ばらつきによる誤差（窓が狭いほど大きい）
%     bias   変化をなまらせる誤差（窓が広いほど大きい）
%     total  2 つを合わせた誤差（2 乗の和の平方根）
%   bias は、2 次と 3 次の曲線で求めた傾きの違いから見積もる。2 つの違いには、ばらつきに
%   よる分も入るので、それを引いた残りを使う。
%
% ずんだもんmatlab研究室 12本目「測定データを積分・微分する」（説明用の例）
arguments
    t (:,1) double
    x (:,1) double
    windows (1,:) double {mustBeNonempty, mustBePositive}
end

windows = sort(windows);
noise = zeros(numel(windows), 1);
bias  = zeros(numel(windows), 1);
for k = 1:numel(windows)
    [d2, e2, s2] = differentiateSignal(t, x, windows(k), 2);
    [d3, e3, s3] = differentiateSignal(t, x, windows(k), 3);
    e2 = e2*s3/s2;                                     % ばらつきの大きさは、曲がりに強い 3 次の方の値を使う
    noise(k) = sqrt(mean(e2.^2));
    bias(k)  = sqrt(max(mean((d3 - d2).^2) - mean(e3.^2 - e2.^2), 0));
end
total = hypot(noise, bias);
T = table(windows', noise, bias, total, VariableNames=["window" "noise" "bias" "total"]);
[~, best] = min(total);
window = windows(best);
if best == 1 || best == numel(windows)
    warning("chooseDerivativeWindow:edge", "候補の端（%g）が選ばれました。候補の範囲を広げてください。", window)
end
end
