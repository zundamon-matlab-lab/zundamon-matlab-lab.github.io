function [Q, report] = integrateRegion(f, xLimits, yLow, yHigh, options)
%INTEGRATEREGION 2 つの変数の式を、決めた範囲で積分する（体積・全体の量）
%   Q = integrateRegion(f, [x1 x2], yLow, yHigh)
%     f(x, y) は、並びを受け取って同じ形の並びを返す式（.* ./ .^ で書く）。
%     yLow・yHigh は、数でも、x の式でもよい（円や三角の範囲を表せる）。
%
%   integral2 には中身のちがう 2 つの方法（tiled・iterated）がある。両方で計算して、
%   合わなければ警告を出す。report に 2 つの答えと差が入る。範囲は有限にする。
%
% ずんだもんmatlab研究室 27本目「式を integral で積分する」（説明用の例）
arguments
    f (1,1) function_handle
    xLimits (1,2) double {mustBeFinite}
    yLow  (1,1) {mustBeA(yLow, ["double" "function_handle"])}
    yHigh (1,1) {mustBeA(yHigh, ["double" "function_handle"])}
    options.RelTol (1,1) double {mustBePositive} = 1e-6
    options.AbsTol (1,1) double {mustBePositive} = 1e-10
end

tolerance = {"RelTol", options.RelTol/100, "AbsTol", options.AbsTol/100};
report.tiled    = integral2(f, xLimits(1), xLimits(2), yLow, yHigh, "Method", "tiled", tolerance{:});
report.iterated = integral2(f, xLimits(1), xLimits(2), yLow, yHigh, "Method", "iterated", tolerance{:});
Q = report.iterated;
report.difference = abs(report.tiled - report.iterated);
report.agree = report.difference <= max(options.AbsTol, options.RelTol*abs(Q));
if ~report.agree
    warning("integrateRegion:disagree", "2 つの方法の答えが合いません（%.6g と %.6g）。", report.tiled, report.iterated)
end
end
