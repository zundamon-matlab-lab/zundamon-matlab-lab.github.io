function R = harmonicResponse(p, F0, omega)
%HARMONICRESPONSE F0*cos(omega*t) の力で揺らし続けたときの、振れ幅と遅れを求める
%   R = harmonicResponse(p, F0, omega) は、揺らす速さ omega [rad/s] ごとに 1 行の表を返す。
%     amplitude       ode45 で計算した振れ幅 [m]
%     amplitudeExact  手で解いた式の振れ幅 [m]
%     lag             ode45 で計算した遅れ [度]（力の山から、位置の山まで）
%     lagExact        手で解いた式の遅れ [度]
%
%   揺らしはじめの、すぐに消える揺れがまざらないように、100 万分の 1 まで消えるのを
%   待ってから、5 往復ぶんの位置に cos と sin を当てはめて振れ幅を読む。
%
% ずんだもんmatlab研究室 25本目「ばねの振動を ode45 で解く」（説明用の例）
arguments
    p (1,1) struct
    F0 (1,1) double {mustBeFinite}
    omega (:,1) double {mustBePositive, mustBeFinite}
end

q = springConstants(p);
if p.c == 0
    error("harmonicResponse:noDamping", "ダンパーがないと、はじめの揺れがずっと消えません。c を 0 より大きくします。")
end
wait = log(1e6)/q.decayRate;

n = numel(omega);
amplitude = zeros(n, 1);
lag = zeros(n, 1);
for i = 1:n
    w = omega(i);
    t = wait + linspace(0, 5*2*pi/w, 201)';
    S = simulateSpring(p, [0; t], 0, 0, Force=@(t) F0*cos(w*t));
    ab = [cos(w*t) sin(w*t)] \ S.position(2:end);   % 13本目の最小二乗
    amplitude(i) = norm(ab);
    lag(i) = atan2d(ab(2), ab(1));
end

amplitudeExact = abs(F0)./hypot(p.k - p.m*omega.^2, p.c*omega);
lagExact = atan2d(p.c*omega, p.k - p.m*omega.^2);
R = table(omega, amplitude, amplitudeExact, lag, lagExact);
end
