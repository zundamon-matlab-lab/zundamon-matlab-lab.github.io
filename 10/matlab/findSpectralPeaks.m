function P = findSpectralPeaks(f, A, minAmplitude, options)
%FINDSPECTRALPEAKS スペクトルの山を探し、目盛りの間まで読む
%   P = findSpectralPeaks(f, A, minAmplitude) は、高さが minAmplitude 以上の山を、
%   高い順に並べた表 P で返す。
%     frequency, amplitude          山と両隣の 3 点の対数に放物線を通した、頂点の周波数と高さ
%     gridFrequency, gridAmplitude  いちばん高い目盛りの値（動画の find と同じ読み方）
%   P = findSpectralPeaks(f, A, minAmplitude, MinDistance=5) は、5 Hz より近い山のうち高い方だけを残す。
%
%   放物線で読む方法は、ハン窓をかけたスペクトルで使う。窓なしでは、漏れの形が
%   放物線に似ていないので、よけいにずれることがある。
%
% ずんだもんmatlab研究室 10本目「FFT で周波数を調べる」（説明用の例）
arguments
    f (:,1) double {mustBeFinite}
    A (:,1) double {mustBeNonnegative, mustBeEqualLength(A, f)}
    minAmplitude (1,1) double {mustBePositive}
    options.MinDistance (1,1) double {mustBeNonnegative} = 0
end

isPeak = islocalmax(A, MinSeparation=options.MinDistance, SamplePoints=f) & A >= minAmplitude;
k = find(isPeak);
[~, order] = sort(A(k), "descend");
k = k(order);

mid   = log(A(k));
left  = log(max(A(k-1), 1e-6*A(k)));     % 0 の対数をさける
right = log(max(A(k+1), 1e-6*A(k)));
shift = 0.5*(left - right)./(left - 2*mid + right);   % 頂点までのずれ（目盛り 1 つ分が 1）
shift(~isfinite(shift)) = 0;                          % 3 点が同じ高さのとき

P = table(f(k) + shift*(f(2) - f(1)), exp(mid - 0.25*(left - right).*shift), f(k), A(k), ...
    VariableNames=["frequency" "amplitude" "gridFrequency" "gridAmplitude"]);
end

function mustBeEqualLength(a, b)
if numel(a) ~= numel(b)
    error("findSpectralPeaks:sizeMismatch", "周波数と振幅の数が違います（%d と %d）。", numel(b), numel(a))
end
end
