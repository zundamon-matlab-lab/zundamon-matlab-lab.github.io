function [r, p] = partialCorrelation(x, y, control)
%PARTIALCORRELATION ほかの量の影響を取り除いた相関係数（偏相関）
%   [r, p] = partialCorrelation(x, y, control) は、x と y のそれぞれから
%   「control の 1 次式で説明できる分」を引き、残りどうしの相関係数を求める。
%   control は 1 列でも、何列でもよい。
%
%   x と y が、どちらも control と一緒に動いているだけなら、r は 0 に近くなる。
%   ただし、測っていない別の量の影響は取り除けない。これも原因の証明ではない。
%
% ずんだもんmatlab研究室 22本目「散布図と相関係数」（説明用の例）
arguments
    x (:,1) double {mustBeFinite}
    y (:,1) double {mustBeFinite}
    control (:,:) double {mustBeFinite}
end

n = numel(x);
df = n - 2 - size(control, 2);
if numel(y) ~= n || size(control, 1) ~= n
    error("partialCorrelation:size", "x・y・control の行の数をそろえてください。")
elseif df < 1
    error("partialCorrelation:tooFewPoints", "点の数が足りません（%d 個）。", n)
end
A = [ones(n, 1) control];
R = corrcoef(x - A*(A \ x), y - A*(A \ y));      % 直線で説明した残りどうし
r = R(1, 2);
p = betainc(max(1 - r^2, 0), df/2, 1/2);
end
