function T = solveHeatPdepe(p, x, t)
%SOLVEHEATPDEPE 同じ問題を、MATLAB の関数 pdepe で解く
%   T = solveHeatPdepe(p, x, t) は、行が場所 x [m]、列が時刻 t [s] の温度を返す。
%   x と t は、どちらも 3 つ以上を小さい順に並べる。p の書き方は solveHeat と同じ。
%   手で解いた式がない条件（まわりへ熱が逃げるなど）の、答え合わせに使う。
%
% ずんだもんmatlab研究室 38本目「熱の伝わり方を差分法で」（説明用の例）
arguments
    p (1,1) struct
    x (1,:) double {mustBeFinite}
    t (1,:) double {mustBeNonnegative}
end

% pdepe の形：c*(時間での変化) = (場所での変化を、もう一度場所で微分したもの) + s
equation = @(~, ~, ~, slope) deal(1/p.alpha, slope, 0);
if isa(p.initial, "function_handle")
    start = p.initial;
else
    start = @(~) p.initial;
end
options = odeset(RelTol=1e-6, AbsTol=1e-6);
T = pdepe(0, equation, start, @ends, x, t, options)';

    function [pl, ql, pr, qr] = ends(~, uLeft, ~, uRight, ~)       % 端の条件は p + q*(温度の傾き) = 0
        [pl, ql] = one(p.left, uLeft, -1);
        [pr, qr] = one(p.right, uRight, 1);
    end
end

function [a, b] = one(side, u, direction)
switch side.type
    case "temperature"
        a = u - side.value;
        b = 0;
    case "insulated"
        a = 0;
        b = 1;
    case "convection"
        a = direction*side.hOverK*(u - side.ambient);
        b = 1;
end
end
