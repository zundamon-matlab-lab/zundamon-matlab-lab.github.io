function R = stepError(f, range, steps)
%STEPERROR 横軸の刻みごとに、折れ線のグラフが本当の曲線からどれだけずれるかを調べる
%   R = stepError(@sin, [0 2*pi], [0.5 0.1]) は、刻みごとに 1 行の表を返す。
%     step      刻み
%     points    点の数（numel(range(1):step:range(2))）
%     maxError  点と点の間を直線でつないだ線と、本当の曲線との、最大のずれ
%   なめらかな曲線なら、刻みを半分にすると、ずれはおよそ 4 分の 1 になる。
%
% ずんだもんmatlab研究室 2本目「MATLABを動かしてみる」（説明用の例）
arguments
    f (1,1) function_handle
    range (1,2) double {mustBeFinite}
    steps (:,1) double {mustBePositive, mustBeFinite}
end
if range(2) <= range(1)
    error("stepError:badRange", "範囲は [小さい数 大きい数] の順に書いてください。")
end
if any(steps > range(2) - range(1))
    error("stepError:stepTooLarge", "刻みが範囲より大きいです。")
end

points   = zeros(numel(steps), 1);
maxError = zeros(numel(steps), 1);
for k = 1:numel(steps)
    x = range(1):steps(k):range(2);
    fine = linspace(x(1), x(end), 40*numel(x));     % 点と点の間を、細かく見る
    points(k) = numel(x);
    maxError(k) = max(abs(interp1(x, f(x), fine) - f(fine)));
end
R = table(steps, points, maxError, VariableNames=["step" "points" "maxError"]);
end
