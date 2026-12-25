function [R, info] = integrateSignal(t, x, rest)
%INTEGRATESIGNAL 測った値を 1 回・2 回積分する。センサーのずれを引き、答えの不確かさも出す
%   R = integrateSignal(t, x) は、時刻 t の値 x を台形則で積分した表 R を返す（最初は 0）。
%     once   1 回積分（電力 → 電力量、加速度 → 速度）
%     twice  2 回積分（加速度 → 位置）
%   R = integrateSignal(t, x, rest) は、本当は 0 だとわかっている時間 rest（[始まり 終わり] を
%   1 行ずつ並べる）の平均を「センサーのずれ」として、積分の前に引く。
%   このとき、once・twice の標準不確かさが onceError・twiceError に入る。
%   info.offset は引いたずれ、info.offsetError はその標準不確かさ、info.noise は点ごとのばらつき。
%
%   不確かさは「ずれは一定で、ばらつきは点ごとに独立」と考えた値。温度などで、ずれが
%   ゆっくり変わるセンサーでは、本当の誤差はこれより大きくなる。
%
% ずんだもんmatlab研究室 12本目「測定データを積分・微分する」（説明用の例）
arguments
    t (:,1) double {mustBeFinite}
    x (:,1) double {mustBeFinite, mustBeEqualLength(x, t)}
    rest (:,2) double {mustBeFinite} = zeros(0, 2)
end

n = numel(t);
if n < 2 || any(diff(t) <= 0)
    error("integrateSignal:timeOrder", "時刻は 2 つ以上、小さい順に並べてください。")
end
isRest = false(n, 1);
for k = 1:size(rest, 1)
    isRest = isRest | (t >= rest(k, 1) & t <= rest(k, 2));
end
m = nnz(isRest);
if ~isempty(rest) && m < 3
    error("integrateSignal:tooFewRestPoints", "止まっている時間の点が %d 個しかありません。", m)
end

info = struct("offset", 0, "offsetError", NaN, "noise", NaN, "restPoints", m);
if m > 0
    info.offset = mean(x(isRest));
    info.noise = std(x(isRest));
    info.offsetError = info.noise/sqrt(m);
end
once  = cumtrapz(t, x - info.offset);
twice = cumtrapz(t, once);

% 不確かさ：答えは「ばらつき × 重み」の合計になるので、重みの 2 乗を足していく。
% ずれの見積もりにも同じ点を使っているので、その分（cross の項）も数える。
h = diff(t);
w = ([h; 0] + [0; h])/2;                               % 台形則の重み
s = t - t(1);
cross1 = s.*cumsum(w.*isRest);
cross2 = s.^2.*(s.*cumsum(w.*isRest) - cumsum(w.*isRest.*s));
var1 = cumsum(w.^2) - 2*cross1/m + s.^2/m;
var2 = s.^2.*cumsum(w.^2) - 2*s.*cumsum(w.^2.*s) + cumsum(w.^2.*s.^2) - cross2/m + s.^4/(4*m);

R = table(t, once, twice, info.noise*sqrt(max(var1, 0)), info.noise*sqrt(max(var2, 0)), ...
    VariableNames=["time" "once" "twice" "onceError" "twiceError"]);
end

function mustBeEqualLength(a, b)
if numel(a) ~= numel(b)
    error("integrateSignal:sizeMismatch", "時刻と値の数が違います（%d と %d）。", numel(b), numel(a))
end
end
