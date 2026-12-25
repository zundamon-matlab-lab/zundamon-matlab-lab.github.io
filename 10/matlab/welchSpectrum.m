function [W, info] = welchSpectrum(x, Fs, segmentSeconds, options)
%WELCHSPECTRUM 区間に分けて平均し、パワースペクトル密度を 95% 区間つきで求める（ウェルチ法）
%   W = welchSpectrum(x, Fs, segmentSeconds) は、x を segmentSeconds 秒ごとの区間に、半分ずつ
%   重ねて分け、ハン窓をかけて FFT した大きさの 2 乗を平均する。W は表で、
%     f      周波数 [Hz]（目盛りは 1/segmentSeconds）
%     psd    パワースペクトル密度 [x の単位の 2 乗 / Hz]。足して目盛りをかけると、およそ x の分散
%     lower, upper  psd の 95% 信頼区間（0 Hz と右端の点では正しくない）
%   info.segments は区間の数、info.dof は区間の重なりを考えた自由度。
%   W = welchSpectrum(..., Overlap=0) で、重ねない。
%
%   区間を長くすると細かい山まで分かれるが、平均する数が減って、ばらつきは大きくなる。
%
% ずんだもんmatlab研究室 10本目「FFT で周波数を調べる」（説明用の例）
arguments
    x (:,1) double {mustBeFinite}
    Fs (1,1) double {mustBePositive, mustBeFinite}
    segmentSeconds (1,1) double {mustBePositive}
    options.Overlap (1,1) double {mustBeNonnegative, mustBeLessThan(options.Overlap, 0.95)} = 0.5
end

L = round(segmentSeconds*Fs);
if L < 8 || L > numel(x)
    error("welchSpectrum:segmentLength", "1 区間が %d 点です。8 点以上、%d 点以下にしてください。", L, numel(x))
end
step  = L - floor(options.Overlap*L);
first = 1:step:(numel(x) - L + 1);
K     = numel(first);
w     = 0.5 - 0.5*cos(2*pi*(0:L-1)'/L);

segments = reshape(x(first + (0:L-1)'), L, K);         % 1 列が 1 区間
X = fft((segments - mean(segments, 1)).*w);
last = floor(L/2) + 1;
psd = mean(abs(X(1:last, :)).^2, 2)/(Fs*sum(w.^2));
psd(2:end-1) = 2*psd(2:end-1);
if mod(L, 2) == 1
    psd(end) = 2*psd(end);
end

% 重なった区間は似た値になるので、その分だけ自由度を減らす
dof = 2*K;
overlapSum = 0;
for j = 1:min(K - 1, ceil(L/step) - 1)
    rho = (sum(w(1:L-j*step).*w(1+j*step:L))/sum(w.^2))^2;
    overlapSum = overlapSum + (1 - j/K)*rho;
end
dof = dof/(1 + 2*overlapSum);

chi2 = @(p) 2*gammaincinv(p, dof/2);                   % カイ二乗分布の、下から p の所の値
W = table((0:last-1)'*Fs/L, psd, dof*psd/chi2(0.975), dof*psd/chi2(0.025), ...
    VariableNames=["f" "psd" "lower" "upper"]);
info = struct("segments", K, "dof", dof);
end
