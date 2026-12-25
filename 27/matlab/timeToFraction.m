function [t, total] = timeToFraction(f, fraction, options)
%TIMETOFRACTION 0 から t までの積分が、全部（0 から無限大まで）の何割かに届く時刻
%   t = timeToFraction(f, 0.95) は、95% に届く時刻を返す。f は 0 以上の値の式
%   （電力・流量など）で、時間がたつと 0 に近づくもの。
%   Scale には、おもに変化する時間のめやすを渡す（はじめは 1）。
%
% ずんだもんmatlab研究室 27本目「式を integral で積分する」（説明用の例）
arguments
    f (1,1) function_handle
    fraction (1,:) double {mustBePositive, mustBeLessThan(fraction, 1)}
    options.Scale (1,1) double {mustBePositive} = 1
end

total = integrateChecked(f, 0, Inf, Scale=options.Scale);
if ~(isfinite(total) && total > 0)
    error("timeToFraction:noTotal", "全部の量が 0 より大きい数になりません。f を見直してください。")
end
t = zeros(size(fraction));
for k = 1:numel(fraction)
    short = @(te) integral(f, 0, te, RelTol=1e-10, AbsTol=1e-13) - fraction(k)*total;
    upper = options.Scale;
    while short(upper) < 0                % 目標をこえるまで、上のはしを 2 倍ずつのばす
        upper = 2*upper;
    end
    t(k) = fzero(short, [0 upper]);
end
end
