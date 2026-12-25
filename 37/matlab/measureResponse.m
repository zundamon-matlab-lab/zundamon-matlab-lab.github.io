function T = measureResponse(files, w, settleSeconds)
%MEASURERESPONSE 正弦波で揺らした記録から、ボード線図の点を不確かさつきで読む
%   T = measureResponse(files, w, settleSeconds) は、CSV（列は t [s]、入力 u、出力 y）を
%   1 つずつ読み、出力 ÷ 入力の倍率と、位相の差を表にする。w は、ファイルの順に並べた
%   揺らした角周波数 [rad/s]。はじめの settleSeconds 秒は、落ち着くまでの分として使わない。
%     w, gain, gainError, phase, phaseError   位相は度。遅れがマイナス
%
% ずんだもんmatlab研究室 37本目「伝達関数とボード線図」（説明用の例）
arguments
    files (1,:) string {mustBeNonempty, mustBeFile}
    w (1,:) double {mustBePositive}
    settleSeconds (1,1) double {mustBeNonnegative}
end

if numel(files) ~= numel(w)
    error("measureResponse:sizeMismatch", "ファイルは %d 個、角周波数は %d 個です。", numel(files), numel(w))
end
R = zeros(numel(w), 4);
for k = 1:numel(w)
    D = readtable(files(k));
    if ~all(ismember(["t" "u" "y"], D.Properties.VariableNames))
        error("measureResponse:missingColumn", "%s に、t・u・y の列がありません。", files(k))
    end
    D = D(D.t >= settleSeconds, :);
    in  = fitSine(D.t, D.u, w(k));
    out = fitSine(D.t, D.y, w(k));
    gain = out.amplitude/in.amplitude;
    R(k, 1) = gain;
    R(k, 2) = gain*hypot(out.amplitudeError/out.amplitude, in.amplitudeError/in.amplitude);
    R(k, 3) = mod(out.phase - in.phase + 270, 360) - 270;         % -270°〜90° の範囲で表す
    R(k, 4) = hypot(out.phaseError, in.phaseError);
end
T = [table(w', VariableNames="w"), ...
    array2table(R, VariableNames=["gain" "gainError" "phase" "phaseError"])];
end
