function T = findOutliers(x, limit)
%FINDOUTLIERS 飛び離れた値に印を付ける（消さない）
%   T = findOutliers(x) は、真ん中の値（中央値）からの離れ方が limit 倍（既定は 3）を
%   こえた値を、表（index：何番目か、value：値、score：離れ方）で返す。なければ空の表。
%
%   平均と標準偏差で探すと、飛び離れた値そのものが標準偏差を大きくして、見つけにくくなる。
%   そこで、中央値と「中央値からの差の中央値」（MAD）を使う。1.4826 をかけるのは、
%   正規分布のときに標準偏差と同じ大きさにするため。
%   見つかっても、すぐに消さない。測定の記録を見て、理由がわかったものだけ外す。
%
% ずんだもんmatlab研究室 17本目「測った値のばらつき」（説明用の例）
arguments
    x {mustBeNumeric, mustBeVector}
    limit (1,1) double {mustBePositive} = 3
end

x = double(x(:));
center = median(x, "omitnan");
spread = 1.4826*median(abs(x - center), "omitnan");
if spread == 0
    error("findOutliers:zeroSpread", "半分以上の値が同じなので、離れ方を計算できません。")
end
score = (x - center)/spread;
index = find(abs(score) > limit);
T = table(index, x(index), score(index), VariableNames=["index" "value" "score"]);
end
