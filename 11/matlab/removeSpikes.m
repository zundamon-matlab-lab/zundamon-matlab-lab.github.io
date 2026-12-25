function [y, isSpike] = removeSpikes(x, window, options)
%REMOVESPIKES 飛び出た値だけを見つけて直す（ほかの点は変えない）
%   [y, isSpike] = removeSpikes(x, window) は、window 点の移動中央値から、ふだんのばらつきの
%   3 倍より離れた点を「飛び出た値」とし、両隣の正しい点を直線でつないだ値に置きかえる。
%   isSpike は、直した点が true の印。何点直したかを、かならず記録に残すこと。
%   ばらつきは、窓の中の中央絶対偏差 × 1.4826（正規分布なら標準偏差と同じ大きさ）で見積もる。
%
%   Threshold=4 のように、何倍で飛び出しとするかを変えられる。
%   MinDeviation=0.3 のようにすると、これより小さい差は直さない。ばらつきのとても小さい、
%   なめらかな信号では、波の山の頂上まで飛び出しと見なされることがあるため。
%
% ずんだもんmatlab研究室 11本目「測定データのノイズを減らす」（説明用の例）
arguments
    x (:,1) double {mustBeFinite}
    window (1,1) double {mustBeInteger, mustBeGreaterThanOrEqual(window, 3)}
    options.Threshold (1,1) double {mustBePositive} = 3
    options.MinDeviation (1,1) double {mustBeNonnegative} = 0
end

center = movmedian(x, window);
spread = -1/(sqrt(2)*erfcinv(3/2))*movmad(x, window);    % かける数は、およそ 1.4826
isSpike = abs(x - center) > max(options.Threshold*spread, options.MinDeviation);

if nnz(~isSpike) < 2
    error("removeSpikes:tooFewPoints", "正しい点が足りません。しきい値を見直してください。")
end
good = find(~isSpike);
bad  = find(isSpike);
y = x;
y(bad) = interp1(good, x(good), min(max(bad, good(1)), good(end)));   % 両端では、いちばん近い正しい点
end
