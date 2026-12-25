function T = exactHeat(p, x, t)
%EXACTHEAT 手で解いた式（フーリエ級数）で、棒の温度を計算する
%   T = exactHeat(p, x, t) は、行が場所 x [m]、列が時刻 t [s] の温度を返す。
%   使えるのは、はじめの温度がどこも同じで、左の端の温度を保ち、右の端が
%   「温度を保つ」か「断熱」のとき。差分法の答え合わせに使う。
%
% ずんだもんmatlab研究室 38本目「熱の伝わり方を差分法で」（説明用の例）
arguments
    p (1,1) struct
    x (:,1) double {mustBeFinite}
    t (1,:) double {mustBePositive}
end
if isa(p.initial, "function_handle") || p.left.type ~= "temperature" ...
        || ~ismember(p.right.type, ["temperature" "insulated"])
    error("exactHeat:notSupported", "この条件の、手で解いた式は用意していません。solveHeatPdepe とくらべてください。")
end

n = 1:1000;                               % 足す項の数
hot = p.left.value;
if p.right.type == "temperature"
    w = n*pi/p.length;
    steady = hot + (p.right.value - hot)*x/p.length;               % 最後に落ち着く温度（まっすぐな線）
    c = 2./(n*pi).*((p.initial - hot) - (-1).^n*(p.initial - p.right.value));
else
    w = (n - 0.5)*pi/p.length;
    steady = hot*ones(size(x));                                    % 最後は全体が左の端の温度
    c = 2*(p.initial - hot)./((n - 0.5)*pi);
end
T = steady + sin(x*w)*(c'.*exp(-p.alpha*w'.^2*t));
end
