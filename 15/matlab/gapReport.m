function G = gapReport(t, x)
%GAPREPORT 続けて欠けている所（NaN）を 1 か所 1 行にまとめた表を作る
%   G の列：
%     first / nMissing   欠けの始まりの番号 / 続けて欠けた点の数
%     from / to          欠けの直前・直後に測れた時刻
%     gap                その間の長さ（to - from）。1 点だけの欠けなら、測る間隔の 2 倍になる
%     place              "途中"、または記録の "始め"・"終わり"（端では from か to が NaN）
%
% ずんだもんmatlab研究室 15本目「測ったデータの欠け（NaN）の扱い」（説明用の例）
arguments
    t (:,1) double {mustBeFinite}
    x (:,1) double
end
if numel(t) ~= numel(x)
    error("gapReport:sizeMismatch", "時刻と値の数がちがいます（%d と %d）。", numel(t), numel(x))
end
edges = diff([false; isnan(x); false]);
first = find(edges == 1);
last  = find(edges == -1) - 1;
nMissing = last - first + 1;
n = numel(first);
from = nan(n, 1);
to   = nan(n, 1);
place = repmat("途中", n, 1);
for k = 1:n
    if first(k) > 1
        from(k) = t(first(k) - 1);
    else
        place(k) = "始め";
    end
    if last(k) < numel(x)
        to(k) = t(last(k) + 1);
    else
        place(k) = "終わり";
    end
end
gap = to - from;
G = table(first, nMissing, from, to, gap, place);
end
