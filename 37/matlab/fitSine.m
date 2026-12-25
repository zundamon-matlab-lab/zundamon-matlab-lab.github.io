function S = fitSine(t, x, w)
%FITSINE 周波数のわかっている正弦波を、測ったデータに最小二乗で当てはめる
%   S = fitSine(t, x, w) は、x = offset + amplitude*sin(w*t + phase) を当てはめた構造体 S を返す。
%     amplitude, amplitudeError  振幅と、その標準不確かさ
%     phase, phaseError          位相と、その標準不確かさ [度]
%     offset                     真ん中の値
%     residual                   残ったずれの標準偏差（ばらつきと、波形のゆがみ）
%   周期の整数倍ぴったりでなくても使える。不確かさは、点ごとのばらつきが独立と考えた値。
%
% ずんだもんmatlab研究室 37本目「伝達関数とボード線図」（説明用の例）
arguments
    t (:,1) double {mustBeFinite}
    x (:,1) double {mustBeFinite}
    w (1,1) double {mustBePositive}
end

if numel(t) ~= numel(x)
    error("fitSine:sizeMismatch", "時刻と値の数が違います（%d と %d）。", numel(t), numel(x))
end
if numel(t) < 6 || (max(t) - min(t))*w < 2*pi
    error("fitSine:recordTooShort", "正弦波の 1 周期より長い記録が要ります。")
end
X = [sin(w*t) cos(w*t) ones(size(t))];
c = X\x;
r = x - X*c;
S.residual = norm(r)/sqrt(numel(x) - 3);
covariance = S.residual^2*inv(X'*X); %#ok<MINV> 3 行 3 列で、係数の不確かさそのものが要る
S.amplitude = hypot(c(1), c(2));
S.phase  = atan2d(c(2), c(1));
S.offset = c(3);
toAmplitude = [c(1) c(2) 0]/S.amplitude;               % 係数が少し動いたときの、振幅と位相の動き方
toPhase     = [-c(2) c(1) 0]/S.amplitude^2;
S.amplitudeError = sqrt(toAmplitude*covariance*toAmplitude');
S.phaseError     = rad2deg(sqrt(toPhase*covariance*toPhase'));
end
