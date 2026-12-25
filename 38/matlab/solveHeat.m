function R = solveHeat(p, endTime, options)
%SOLVEHEAT 棒の温度の変わり方を、差分法で計算する
%   R = solveHeat(p, endTime) は、0 秒から endTime 秒までを計算する。
%
%   p は構造体：
%     length   棒の長さ [m]          alpha   熱拡散率 [m^2/s]
%     initial  はじめの温度 [℃]。数か、場所 x [m] の式（@(x) ...）
%     left, right  端の条件。次のどれか
%        struct("type", "temperature", "value", 100)              温度を保つ
%        struct("type", "insulated")                              断熱（熱が出入りしない）
%        struct("type", "convection", "hOverK", 20, "ambient", 25)
%            まわりの空気や水に熱が逃げる。hOverK は 熱伝達率÷熱伝導率 [1/m]
%
%   R は構造体：x 場所 [m]、t 時刻 [s]、T 温度（行が場所、列が時刻）、
%              r = alpha*dt/dx^2、overshoot ありえない温度になった大きさ [℃]
%
%   名前で変えられる設定：
%     Nodes      点の数（はじめは 21）      TimeStep  時間の刻み [s]（はじめは 0.1）
%     SaveEvery  何秒ごとに残すか（はじめは TimeStep と同じ）
%     Method     "explicit" 陽解法、"implicit" 陰解法（はじめの設定）、
%                "crank-nicolson" 2 つの中間（時間の刻みに対して、ずれが小さくなりやすい）
%     SoftStart  "crank-nicolson" の最初の 2 回だけ、半分の刻みの陰解法にするか
%                （はじめは true。急な温度の差から始まるときの、ギザギザを防ぐ）
%
% ずんだもんmatlab研究室 38本目「熱の伝わり方を差分法で」（説明用の例）
arguments
    p (1,1) struct
    endTime (1,1) double {mustBePositive, mustBeFinite}
    options.Nodes (1,1) double {mustBeInteger, mustBeGreaterThanOrEqual(options.Nodes, 3)} = 21
    options.TimeStep (1,1) double {mustBePositive} = 0.1
    options.SaveEvery (1,1) double = NaN
    options.Method (1,1) string {mustBeMember(options.Method, ["explicit" "implicit" "crank-nicolson"])} = "implicit"
    options.SoftStart (1,1) logical = true
end

n  = options.Nodes;
dt = options.TimeStep;
if isnan(options.SaveEvery)
    options.SaveEvery = dt;
end
nSteps = wholeNumber(endTime/dt, "endTime");
skip   = wholeNumber(options.SaveEvery/dt, "SaveEvery");

x  = linspace(0, p.length, n)';
dx = x(2) - x(1);
R.r = p.alpha*dt/dx^2;

% ---- 式を「温度の変わる速さ = M*T + g」の形にする（M は 3 本の対角だけのスパース行列） ----
e = ones(n, 1);
M = spdiags([e -2*e e], -1:1, n, n);
g = zeros(n, 1);
[M, g] = setEnd(M, g, 1, 2, p.left, dx);
[M, g] = setEnd(M, g, n, n - 1, p.right, dx);
M = p.alpha/dx^2*M;
g = p.alpha/dx^2*g;

T = startTemperature(p, x);
limits = [T; boundaryValue(p.left); boundaryValue(p.right)];   % 温度は、この最小と最大の間のはず

% ---- 時間を進める行列：A*(次の温度) = B*(今の温度) + dt*g ----
theta = find(options.Method == ["explicit" "crank-nicolson" "implicit"])/2 - 0.5;   % 0・0.5・1
longest = 1/full(max(-diag(M)));                               % 陽解法で使える、いちばん長い刻み
if theta == 0 && dt > longest*(1 + 1e-12)
    error("solveHeat:unstable", "陽解法では、刻みを %.4g 秒以下にします（今は %.4g 秒、r = %.2f）。", longest, dt, R.r)
end
B = speye(n) + (1 - theta)*dt*M;
A = decomposition(speye(n) - theta*dt*M);                      % 何度も使うので、先に分解しておく

R.x = x;
R.t = (0:skip:nSteps)*dt;
R.T = zeros(n, numel(R.t));
R.T(:, 1) = T;
for k = 1:nSteps
    if theta == 0
        T = B*T + dt*g;
    elseif theta == 0.5 && options.SoftStart && k <= 2
        T = A\(A\(T + dt/2*g) + dt/2*g);                       % 半分の刻みの陰解法を 2 回
    else
        T = A\(B*T + dt*g);
    end
    limits = [min([limits; T]); max([limits; T])];
    if mod(k, skip) == 0
        R.T(:, k/skip + 1) = T;
    end
end

first = [startTemperature(p, x); boundaryValue(p.left); boundaryValue(p.right)];
R.overshoot = max([limits(2) - max(first), min(first) - limits(1), 0]);
if R.overshoot > 1e-6*max(1, max(first) - min(first))
    warning("solveHeat:overshoot", ...
        "はじめの温度と端の温度の範囲を、%.3g ℃はみ出しました。時間の刻みを小さくしてください。", R.overshoot)
end
end

function [M, g] = setEnd(M, g, k, inner, side, dx)
% 端の点 k の式を書く。inner はその内どなり
M(k, :) = 0;
switch side.type
    case "temperature"                                         % ずっと同じ温度（変わる速さ 0）
    case "insulated"                                           % 外側の見えない点 = 内どなり
        M(k, [k inner]) = [-2 2];
    case "convection"                                          % 逃げる熱 = hOverK*(温度 - まわり)
        M(k, [k inner]) = [-2 - 2*dx*side.hOverK, 2];
        g(k) = 2*dx*side.hOverK*side.ambient;
    otherwise
        error("solveHeat:badEnd", "端の条件 %s は使えません。", side.type)
end
end

function T = startTemperature(p, x)
if isa(p.initial, "function_handle")
    T = p.initial(x).*ones(size(x));
else
    T = p.initial*ones(size(x));
end
if p.left.type == "temperature",  T(1)   = p.left.value;  end
if p.right.type == "temperature", T(end) = p.right.value; end
end

function v = boundaryValue(side)
v = zeros(0, 1);
if side.type == "convection", v = side.ambient; end
end

function n = wholeNumber(ratio, name)
n = round(ratio);
if n < 1 || abs(ratio - n) > 1e-6*n
    error("solveHeat:timeStep", "%s は、TimeStep でちょうど割り切れる値にします。", name)
end
end
