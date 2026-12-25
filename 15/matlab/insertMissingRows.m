function [t, x, nInserted] = insertMissingRows(t, x, interval)
%INSERTMISSINGROWS 記録が抜けた時刻に、値が NaN の行を入れる
%   [t, x, nInserted] = insertMissingRows(t, x, interval) は、interval おきの時刻をそろえる。
%   測定器によっては、測れなかった行を書かずに飛ばす。そのままだと isnan では見つからない。
%
%   時刻が interval の 1/4 より大きくずれている記録や、同じ時刻の重なりはエラーにする。
%
% ずんだもんmatlab研究室 15本目「測ったデータの欠け（NaN）の扱い」（説明用の例）
arguments
    t (:,1) double {mustBeFinite, mustBeNonempty}
    x (:,1) double
    interval (1,1) double {mustBePositive, mustBeFinite}
end
if numel(t) ~= numel(x)
    error("insertMissingRows:sizeMismatch", "時刻と値の数がちがいます（%d と %d）。", numel(t), numel(x))
end
place = (t - t(1))/interval;                 % 0, 1, 2, … になるはず
k = round(place);
if any(abs(place - k) > 0.25)
    error("insertMissingRows:notRegular", "時刻が %g おきになっていません。interval を確かめてください。", interval)
end
if any(diff(k) <= 0)
    error("insertMissingRows:timeOrder", "時刻は、小さい順に、重ならないように並べてください。")
end
tAll = t(1) + (0:k(end))'*interval;
xAll = nan(size(tAll));
tAll(k+1) = t;                               % 記録のある時刻は、もとの数のまま使う
xAll(k+1) = x;
nInserted = numel(tAll) - numel(t);
t = tAll;
x = xAll;
end
