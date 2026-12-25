function M = stabilityMargins(num, den)
%STABILITYMARGINS 一巡伝達関数 L(s) = num(s)/den(s) の安定余裕を求める
%   M = stabilityMargins(num, den) は、L にマイナスのフィードバックをかけたときの構造体 M を返す。
%     gainMargin   ゲイン余裕（倍率）。位相が -180° の所で、あと何倍で大きさが 1 になるか
%     phaseMargin  位相余裕 [度]。大きさが 1 の所で、-180° まであと何度か
%     wGain, wPhase  それを読んだ角周波数 [rad/s]
%     poles        閉ループの極（den(s) + num(s) = 0 の解）
%     stable       閉ループが安定か（極の実数の部分が、全部マイナスか）
%   当てはまる周波数がないときは、余裕が Inf、角周波数が NaN。
%   いくつもあるときは、いちばん余裕の小さい所を返す。
%
%   大きさが 1 になる条件も、位相が 180° の倍数になる条件も、w の多項式 = 0 の形になるので、
%   周波数を細かく刻んで探さずに、roots で全部求める。
%
% ずんだもんmatlab研究室 37本目「伝達関数とボード線図」（説明用の例）
arguments
    num (1,:) double {mustBeNonempty, mustBeFinite}
    den (1,:) double {mustBeNonempty, mustBeFinite}
end

if den(1) == 0
    error("stabilityMargins:leadingZero", "分母のいちばん次数の高い係数が 0 です。")
end
if numel(num) > numel(den)
    error("stabilityMargins:improper", "分子の次数が、分母の次数より高くなっています。")
end
n = numel(den) - 1;
num = [zeros(1, n + 1 - numel(num)) num];              % 長さをそろえる
powers = 1i.^(n:-1:0);
N = num.*powers;                                       % num(jw) を、w の多項式で表した係数
D = den.*powers;

w = positiveRoots(real(conv(N, conj(N)) - conv(D, conj(D))));    % |num(jw)|^2 = |den(jw)|^2
pm = mod(180/pi*angle(freqResponse(num, den, w)) + 180, 360);
pm(pm > 180) = pm(pm > 180) - 360;
[M.phaseMargin, M.wPhase] = smallest(pm, w, abs(pm));

w = positiveRoots(imag(conv(N, conj(D))));             % num(jw)/den(jw) が実数になる所
L = freqResponse(num, den, w);
w = w(real(L) < 0);                                    % そのうち、マイナス側（-180°）だけ
gm = 1./abs(L(real(L) < 0));
[M.gainMargin, M.wGain] = smallest(gm, w, abs(log(gm)));

M.poles  = roots(den + num);
M.stable = all(real(M.poles) < 0);
end

function w = positiveRoots(p)
r = roots(p);
w = real(r(abs(imag(r)) < 1e-6*abs(r) & real(r) > 0));
end

function [margin, w] = smallest(margins, ws, distance)
[~, i] = min(distance);
if isempty(i)
    margin = Inf;
    w = NaN;
else
    margin = margins(i);
    w = ws(i);
end
end
