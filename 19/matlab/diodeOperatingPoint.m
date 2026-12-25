function [V, I] = diodeOperatingPoint(Vs, R, Is, Vt)
%DIODEOPERATINGPOINT 電源・抵抗・ダイオードの直列回路の動作点を求める
%   [V, I] = diodeOperatingPoint(Vs, R, Is, Vt)
%     Vs 電源の電圧 [V]        R  抵抗 [Ω]
%     Is 逆方向飽和電流 [A]    Vt 熱電圧 [V]
%     V  ダイオードの電圧 [V]  I  電流 [A]
%   どれか（または全部）を同じ大きさの並びにすると、1 つずつ解いて並びで返す。
%
%   解く式は 抵抗の電流 − ダイオードの電流 = 0。
%       (Vs - V)/R - Is*(exp(V/Vt) - 1) = 0
%   区間 [0, 上のはし] の両はしで必ず符号が変わるように、上のはしを式から決める。
%   電流は Vs/R より大きくならないので、V も「その電流が流れるときの電圧」より下になる。
%
% ずんだもんmatlab研究室 19本目「方程式を fzero で解く」（説明用の例）
arguments
    Vs double {mustBePositive, mustBeFinite}
    R  double {mustBePositive, mustBeFinite}
    Is double {mustBePositive, mustBeFinite} = 1e-12
    Vt double {mustBePositive, mustBeFinite} = 0.02585
end

V = 0*(Vs + R + Is + Vt);                   % 1 つの数と並びをまぜて渡せるように、大きさをそろえる
Vs = Vs + V;
R  = R + V;
Is = Is + V;
Vt = Vt + V;
for k = 1:numel(V)
    f = @(v) (Vs(k) - v)/R(k) - Is(k)*expm1(v/Vt(k));   % expm1(x) は exp(x) - 1 を正確に計算する
    upper = Vt(k)*log1p(Vs(k)/(R(k)*Is(k)));
    V(k) = fzero(f, [0 upper]);
end
I = (Vs - V)./R;
end
