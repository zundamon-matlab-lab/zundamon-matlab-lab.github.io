function [f, A] = hannSpectrum(x, Fs)
%HANNSPECTRUM ハン窓をかけた片側の振幅スペクトル（10本目の内容を短くまとめたもの）
%   [f, A] = hannSpectrum(x, Fs) は、周波数 f [Hz] と振幅 A（x と同じ単位）を返す。
%   揺れや段差の成分が遠くの周波数まで漏れにくいので、小さい電源ノイズを探しやすい。
%
% ずんだもんmatlab研究室 36本目「測定データの50 Hzの電源ノイズを取り除く」（説明用の例）
arguments
    x (:,1) double {mustBeFinite}
    Fs (1,1) double {mustBePositive}
end

N = numel(x);
w = 0.5 - 0.5*cos(2*pi*(0:N-1)'/N);
X = fft((x - mean(x)).*w);
f = (0:floor(N/2))'*Fs/N;
A = 2*abs(X(1:numel(f)))/sum(w);
end
