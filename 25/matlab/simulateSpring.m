function S = simulateSpring(p, t, x0, v0, options)
%SIMULATESPRING ばね・おもり・ダンパーの動きを ode45 で計算する
%   S = simulateSpring(p, t, x0, v0) は、時刻 t [s] での位置と速度を表で返す。
%   S = simulateSpring(..., Force=@(t) cos(9*t)) で、外から力 [N] を加える。
%   m x'' + c x' + k x = Force(t) を、位置と速度の 2 本の式に分けて解く。
%
%   許すずれは、はじめから小さめ（RelTol = 1e-8）にしてある。
%
% ずんだもんmatlab研究室 25本目「ばねの振動を ode45 で解く」（説明用の例）
arguments
    p (1,1) struct
    t (:,1) double {mustBeFinite, mustBeLongEnough}
    x0 (1,1) double {mustBeFinite}
    v0 (1,1) double {mustBeFinite}
    options.Force (1,1) function_handle = @(t) 0
    options.RelTol (1,1) double {mustBePositive} = 1e-8
end

springConstants(p);                       % 値がおかしければ、ここで止まる
force = options.Force;
f = @(t, y) [y(2); (force(t) - p.k*y(1) - p.c*y(2))/p.m];
[~, Y] = ode45(f, t, [x0; v0], odeset(RelTol=options.RelTol, AbsTol=1e-10));
if size(Y, 1) < numel(t)
    error("simulateSpring:stopped", "計算が途中で止まりました。値と力の式を見直してください。")
end
S = table(t, Y(:, 1), Y(:, 2), VariableNames=["time" "position" "velocity"]);
end

function mustBeLongEnough(t)
if numel(t) < 3 || any(diff(t) <= 0)
    error("simulateSpring:badTime", "時刻は 3 つ以上、小さい順に並べます（例：0:0.01:5）。")
end
end
