function q = springConstants(p)
%SPRINGCONSTANTS ばね・おもり・ダンパーの、揺れの特ちょうを表す数を求める
%   p は構造体：p.m 質量 [kg]、p.k ばね定数 [N/m]、p.c ダンパーの係数 [N·s/m]
%   q は構造体：
%     omega0     ダンパーがないときに揺れる速さ √(k/m) [rad/s]
%     f0         その周波数 [Hz]
%     cCritical  揺れるか揺れないかの境目（臨界減衰）の c、2√(mk)
%     zeta       減衰比 c/cCritical（1 より小さいと、揺れながら止まる）
%     omegaD     ダンパーがあるときに実際に揺れる速さ [rad/s]（揺れないときは NaN）
%     decayRate  揺れの大きさが減る速さ [1/s]。exp(-decayRate*t) の形で小さくなる
%     omegaPeak  外から揺らしたとき、振れ幅がいちばん大きくなる速さ [rad/s]（山がないときは NaN）
%
% ずんだもんmatlab研究室 25本目「ばねの振動を ode45 で解く」（説明用の例）
arguments
    p (1,1) struct
end

if ~all(isfield(p, ["m" "k" "c"])) || p.m <= 0 || p.k <= 0 || p.c < 0
    error("springConstants:badParameter", "p.m と p.k は 0 より大きい数、p.c は 0 以上の数にします。")
end

q.omega0    = sqrt(p.k/p.m);
q.f0        = q.omega0/(2*pi);
q.cCritical = 2*sqrt(p.m*p.k);
q.zeta      = p.c/q.cCritical;
if q.zeta < 1
    q.omegaD    = q.omega0*sqrt(1 - q.zeta^2);
    q.decayRate = q.zeta*q.omega0;
else
    q.omegaD    = NaN;
    q.decayRate = q.omega0*(q.zeta - sqrt(q.zeta^2 - 1));   % 2 つある速さのうち、おそい方
end
if q.zeta < 1/sqrt(2)
    q.omegaPeak = q.omega0*sqrt(1 - 2*q.zeta^2);
else
    q.omegaPeak = NaN;
end
end
