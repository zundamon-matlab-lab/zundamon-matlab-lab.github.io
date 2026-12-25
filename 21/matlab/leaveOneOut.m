function e = leaveOneOut(x, y, v, options)
%LEAVEONEOUT 1 点ずつ隠し、残りの点から見積もった値と、測った値の差を調べる
%   e(k) = 見積もり - 測った値。面の「当たりぐあい」の目安になる。
%   いちばん外側の点は、隠すと囲む範囲の外に出るので NaN になる。
%   隠した分だけ点がまばらになるので、本当のずれより大きめに出やすい。
%
% ずんだもんmatlab研究室 21本目「2次元のデータをグラフに」（説明用の例）
arguments
    x (:,1) double {mustBeFinite}
    y (:,1) double {mustBeFinite}
    v (:,1) double {mustBeFinite}
    options.Method (1,1) string {mustBeMember(options.Method, ["natural" "linear"])} = "natural"
end
if numel(v) < 5
    error("leaveOneOut:tooFewPoints", "5 点以上の測定が必要です（%d 点）。", numel(v))
end
e = nan(size(v));
for k = 1:numel(v)
    keep = true(size(v));
    keep(k) = false;
    F = scatteredInterpolant(x(keep), y(keep), v(keep), options.Method, "none");
    e(k) = F(x(k), y(k)) - v(k);
end
end
