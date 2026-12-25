function [y, f0, amplitude] = subtractSines(x, Fs, f0, harmonics)
%SUBTRACTSINES 電源のノイズを正弦波として当てはめ、引き算で取り除く
%   [y, f0, amplitude] = subtractSines(x, Fs, f0, harmonics) は、f0 [Hz] の harmonics 倍
%   （たとえば [1 3]）の正弦波を最小二乗で当てはめて x から引く。f0 は、記録の長さで決まる
%   目盛り 1 つ分（1/記録の秒数）の範囲で、いちばんよく合う値に直して返す。amplitude は振幅。
%
%   段差や速い変化がなまらず、両端のずれも小さい。ただし、記録のはじめから終わりまで、
%   ノイズの大きさと周波数が変わらないときだけ使える。変わるときは、ノッチフィルターを使う。
%
% ずんだもんmatlab研究室 36本目「測定データの50 Hzの電源ノイズを取り除く」（説明用の例）
arguments
    x (:,1) double {mustBeFinite}
    Fs (1,1) double {mustBePositive}
    f0 (1,1) double {mustBePositive}
    harmonics (1,:) double {mustBeNonempty, mustBeInteger, mustBePositive}
end

t = (0:numel(x)-1)'/Fs;
if f0*t(end) < 10
    error("subtractSines:recordTooShort", "ノイズが 10 周期以上入る長さの記録が要ります。")
end
waves = @(f) [sin(2*pi*f*t.*harmonics) cos(2*pi*f*t.*harmonics) ones(size(t))];
halfStep = 0.5/t(end);
f0 = fminbnd(@(f) norm(x - waves(f)*(waves(f)\x)), f0 - halfStep, f0 + halfStep, optimset(TolX=1e-7));

W = waves(f0);
c = W\x;
y = x - W(:, 1:end-1)*c(1:end-1);                      % 一定の値（最後の列）は残す
m = numel(harmonics);
amplitude = hypot(c(1:m), c(m+1:2*m))';
end
