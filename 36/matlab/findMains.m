function [f0, H] = findMains(x, Fs, options)
%FINDMAINS 電源のノイズが 50 Hz か 60 Hz かと、どの高調波があるかを調べる
%   [f0, H] = findMains(x, Fs) は、電源の周波数 f0 [Hz] と、見つかった成分の表 H を返す。
%     harmonic   何倍の周波数か（1 が電源の周波数そのもの）
%     frequency  山の周波数 [Hz]
%     amplitude  振幅（x と同じ単位）
%     ratio      まわりの周波数の大きさ（中央値）の何倍か
%   ratio が MinRatio（既定は 5）以上の山だけを、電源のノイズとして数える。
%   見つからないときは、f0 が NaN、H が空の表になる。
%
%   50 Hz か 60 Hz の近くに、機械の回転など本物の揺れがあるときは、区別できない。
%
% ずんだもんmatlab研究室 36本目「測定データの50 Hzの電源ノイズを取り除く」（説明用の例）
arguments
    x (:,1) double {mustBeFinite}
    Fs (1,1) double {mustBePositive}
    options.MinRatio (1,1) double {mustBePositive} = 5
end

if numel(x)/Fs < 1 || Fs/2 < 75
    error("findMains:recordTooShort", "1 秒以上、1 秒に 150 回以上の記録が要ります（%.2g 秒、%.4g 回）。", numel(x)/Fs, Fs)
end
[f, A] = hannSpectrum(x, Fs);
[f50, a50, r50] = readPeak(f, A, 50);
[f60, a60, r60] = readPeak(f, A, 60);
if max(r50, r60) < options.MinRatio
    f0 = NaN;
    H = array2table(zeros(0, 4), VariableNames=["harmonic" "frequency" "amplitude" "ratio"]);
    return
end
f0 = f50;
if r60 >= options.MinRatio && (a60 > a50 || r50 < options.MinRatio)
    f0 = f60;
end

count = floor((Fs/2 - 3)/f0);
R = zeros(count, 4);
for k = 1:count
    [frequency, amplitude, ratio] = readPeak(f, A, k*f0);
    R(k, :) = [k frequency amplitude ratio];
end
H = array2table(R(R(:, 4) >= options.MinRatio, :), ...
    VariableNames=["harmonic" "frequency" "amplitude" "ratio"]);
end

function [frequency, amplitude, ratio] = readPeak(f, A, center)
% center の前後 1.5 Hz でいちばん高い点を探し、対数の放物線で目盛りの間まで読む
near = find(abs(f - center) <= 1.5 & f > 0 & f < f(end));
[~, i] = max(A(near));
k = near(i);
around = abs(f - center) > 3 & abs(f - center) <= 12;
ratio = A(k)/median(A(around));
y = log(max(A(k-1:k+1), 1e-6*A(k) + realmin));
shift = 0.5*(y(1) - y(3))/(y(1) - 2*y(2) + y(3));
if ~isfinite(shift) || abs(shift) > 1
    shift = 0;                                     % 山の頂上ではないとき
end
frequency = f(k) + shift*(f(2) - f(1));
amplitude = exp(y(2) - 0.25*(y(1) - y(3))*shift);
end
