function [t, w, i] = motor_rk4(p, tin, Vin, tend, interp, load)
% Simulink のモデル motor_v1・motor_v2 と同じ式を、RK4（刻み 1e-5 秒）で解く（説明用の例。Simulink がなくても動く）
% ずんだもんmatlab研究室 35本目「DCモーターの速度制御を要求仕様から論文の図まで」
%   p      R・L・K・J・b・Tf の入った構造体（Tf = 0 にすると、粘性摩擦だけの motor_v1 と同じ）
%   tin    入れる電圧の時刻（縦1列）
%   Vin    入れる電圧（縦1列。何列か並べると、列ごとに別のシミュレーションになる）
%   tend   終了時間 [s]
%   interp true：点と点の間を直線で結ぶ（From Workspace の「データを内挿する」がオン）
%          false（既定）：次の点まで前の点の値を保つ（内挿がオフ）
%   load   [かける時刻, 負荷のトルク]（省くと負荷なし）
% 答え：1 ms ごとの時刻 t（縦1列）、速さ w [rad/s] と電流 i [A]（列ごとに1つのシミュレーション）
if nargin < 5
    interp = false;
end
if nargin < 6
    load = [Inf 0];
end
if interp
    meth = 'linear';
else
    meth = 'previous';
end
h = 1e-5;                         % 計算の刻み [s]
n = round(tend/h);                % 刻みの数
rec = round(1e-3/h);              % 1 ms ごとに記録する
s = (0:n-1)'*h;                   % 各刻みの始まりの時刻
% RK4 で使う時刻（刻みの始め・真ん中・終わり）の電圧を、先にまとめて求めておく
% （時刻の小さな計算誤差で、点の上なのに前の点の値を選ばないように、ほんの少し足す）
V0 = interp1(tin, Vin, min(s + 1e-12, tin(end)), meth);
Vh = interp1(tin, Vin, min(s + h/2 + 1e-12, tin(end)), meth);
V1 = interp1(tin, Vin, min(s + h + 1e-12, tin(end)), meth);
nr = size(Vin, 2);
x = zeros(2, nr);                 % 1行目が電流 i、2行目が速さ w
nk = floor(n/rec);
t = (0:nk)'*rec*h;
w = zeros(nk+1, nr);
i = zeros(nk+1, nr);
for k = 1:n
    k1 = deriv(s(k), x, V0(k,:), p, load);
    k2 = deriv(s(k) + h/2, x + h/2*k1, Vh(k,:), p, load);
    k3 = deriv(s(k) + h/2, x + h/2*k2, Vh(k,:), p, load);
    k4 = deriv(s(k) + h, x + h*k3, V1(k,:), p, load);
    xn = x + h/6*(k1 + 2*k2 + 2*k3 + k4);
    st = x(2,:) > 0 & xn(2,:) < 0;    % 止まったら、0 にとどめる
    xn(2, st) = 0;
    x = xn;
    if mod(k, rec) == 0
        i(k/rec+1, :) = x(1,:);
        w(k/rec+1, :) = x(2,:);
    end
end
end

function dx = deriv(tt, x, V, p, load)
% 2つの式：電流の増え方 = (V - R*i - K*w)/L、速さの増え方 = (K*i - 摩擦 - 負荷)/J
i = x(1,:);
w = x(2,:);
tl = load(2)*(tt >= load(1));                % 負荷のトルク
fr = p.b*w + p.Tf*sign(w);                   % 粘性摩擦とクーロン摩擦（Coulomb and Viscous Friction と同じ式）
tm = p.K*i - fr - tl;                        % 軸を回す力の合計
tm(w == 0 & abs(p.K*i - tl) <= p.Tf) = 0;    % 止まっていて、摩擦に勝てないときは動かない
dx = [(V - p.R*i - p.K*w)/p.L; tm/p.J];
end
