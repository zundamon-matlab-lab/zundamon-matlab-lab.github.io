function [t, w, u] = speed_pi_rk4(p, P, I, aw, r)
% Simulink のモデル speed_pi と同じ計算を、RK4（刻み 1e-5 秒）で解く（説明用の例。Simulink がなくても動く）
% ずんだもんmatlab研究室 35本目「DCモーターの速度制御を要求仕様から論文の図まで」
%   p   R・L・K・J・b・Tf の入った構造体（motor_v2 と同じモーター）
%   P・I  PI のゲイン（PID Controller の並列の形：電圧 = P*e + I*(e の積分)）
%   aw  アンチワインドアップ 'clamping'（既定）か 'none'
%   r   目標の速さ [rad/s]（既定 209.44 = 2000 rpm）
% P・I や p の R・K・J に何個か値を並べると、まとめて計算する（sim(in) に SimulationInput を並べるのと同じ。
% 列ごとに1つのシミュレーション）。
% モデルの中身：目標は 0.1 秒で 0 → r（Step）、負荷は 0.4 秒で 0 → 0.01 N·m（Step）、
% 電圧は ±12 V で制限（出力の飽和）、終了時間 0.8 秒
% 答え：0.1 ms ごとの時刻 t（縦1列）、速さ w [rad/s]、電圧 u [V]（列ごとに1つのシミュレーション）
if nargin < 4
    aw = 'clamping';
end
if nargin < 5
    r = 209.44;
end
c.r = r;  c.tr = 0.1;              % 目標と、目標を変える時刻
c.TL = 0.01;  c.tL = 0.4;          % 負荷のトルクと、かける時刻
c.Umax = 12;                       % 電圧の上限
c.clamp = strcmp(aw, 'clamping');
nr = max([numel(P), numel(I), numel(p.R), numel(p.L), numel(p.K), numel(p.J), numel(p.b), numel(p.Tf)]);
row = @(v) reshape(v, 1, []) .* ones(1, nr);   % 1つの値でも、並べた値でも、横1列の nr 個にそろえる
c.P = row(P);  c.I = row(I);
c.R = row(p.R);  c.L = row(p.L);  c.K = row(p.K);  c.J = row(p.J);  c.b = row(p.b);  c.Tf = row(p.Tf);
h = 1e-5;                          % 計算の刻み [s]
n = round(0.8/h);                  % 終了時間 0.8 秒
rec = 10;                          % 0.1 ms ごとに記録する
x = zeros(3, nr);                  % 1行目が電流 i、2行目が速さ w、3行目が積分の値（I*e の積分）
nk = floor(n/rec);
t = (0:nk)'*rec*h;
w = zeros(nk+1, nr);
u = zeros(nk+1, nr);
for k = 1:n
    s = (k-1)*h;
    k1 = deriv(s, x, c);
    k2 = deriv(s + h/2, x + h/2*k1, c);
    k3 = deriv(s + h/2, x + h/2*k2, c);
    k4 = deriv(s + h, x + h*k3, c);
    xn = x + h/6*(k1 + 2*k2 + 2*k3 + k4);
    st = x(2,:) > 0 & xn(2,:) < 0;     % 止まったら、0 にとどめる
    xn(2, st) = 0;
    x = xn;
    if mod(k, rec) == 0
        [~, uk] = deriv(s + h, x, c);
        w(k/rec+1, :) = x(2,:);
        u(k/rec+1, :) = uk;
    end
end
end

function [dx, u] = deriv(tt, x, c)
i = x(1,:);
w = x(2,:);
xi = x(3,:);
e = c.r*(tt >= c.tr) - w;                      % ずれ = 目標 - 速さ（Sum の +-）
uraw = c.P.*e + xi;                            % PI の出力（制限する前）
u = min(max(uraw, -c.Umax), c.Umax);           % 出力の飽和 ±12 V
di = c.I.*e;                                   % 積分に入る値
if c.clamp                                     % clamping：制限の外にいて、積分でもっと外へ向かうときだけ止める
    di(abs(uraw) > c.Umax & di.*uraw > 0) = 0;
end
tl = c.TL*(tt >= c.tL);                        % 負荷のトルク
fr = c.b.*w + c.Tf.*sign(w);                   % 粘性摩擦とクーロン摩擦
tm = c.K.*i - fr - tl;                         % 軸を回す力の合計
tm(w == 0 & abs(c.K.*i - tl) <= c.Tf) = 0;     % 止まっていて、摩擦に勝てないときは動かない
dx = [(u - c.R.*i - c.K.*w)./c.L; tm./c.J; di];
end
