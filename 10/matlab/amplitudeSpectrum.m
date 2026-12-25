function [f, A] = amplitudeSpectrum(x, Fs, options)
%AMPLITUDESPECTRUM 片側の振幅スペクトル（点の数は偶数でも奇数でもよい）
%   [f, A] = amplitudeSpectrum(x, Fs) は、周波数 f [Hz] と振幅 A（x と同じ単位）を返す。
%   振幅 1 の波が目盛りにちょうど合えば、A も 1 になる（動画の P1 と同じ）。
%   [f, A] = amplitudeSpectrum(x, Fs, Window="hann") は、両端を 0 に近づけるハン窓をかける。
%     遠くの周波数への漏れが小さくなるかわりに、山の幅は広がる。
%   [f, A] = amplitudeSpectrum(x, Fs, RemoveMean=false) は、平均を引かない（0 Hz も見たいとき）。
%
% ずんだもんmatlab研究室 10本目「FFT で周波数を調べる」（説明用の例）
arguments
    x (:,1) double {mustBeNonempty, mustBeFinite}
    Fs (1,1) double {mustBePositive, mustBeFinite}
    options.Window (1,1) string {mustBeMember(options.Window, ["none" "hann"])} = "none"
    options.RemoveMean (1,1) logical = true
end

N = numel(x);
if options.RemoveMean
    x = x - mean(x);
end
if options.Window == "hann"
    w = 0.5 - 0.5*cos(2*pi*(0:N-1)'/N);
else
    w = ones(N, 1);
end

X = fft(x.*w);
last = floor(N/2) + 1;                   % 0 Hz から、わかる中でいちばん高い周波数まで
A = abs(X(1:last))/sum(w);               % 窓で小さくなった分は、sum(w) で割って戻す
if mod(N, 2) == 0
    A(2:end-1) = 2*A(2:end-1);           % 偶数：最後の点（Fs/2）には相手がない
else
    A(2:end) = 2*A(2:end);               % 奇数：最後の点にも、マイナス側の相手がある
end
f = (0:last-1)'*Fs/N;
end
