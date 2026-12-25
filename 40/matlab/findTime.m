function index = findTime(t, target, tolerance)
%FINDTIME 時刻の並びから、目当ての時刻の番号を、許す幅つきで探す
%   index = findTime(t, 0.3) は、t の中で 0.3 との差が 1e-9 以下の番号を返す。
%   target は並びでもよい。find(t == 0.3) とちがい、
%     見つからない … エラー findTime:notFound（いちばん近い時刻も表示）
%     2 つ以上ある … エラー findTime:ambiguous（許す幅が広すぎる）
%   で止まるので、空っぽのまま計算が進んでしまうことがない。
%
% ずんだもんmatlab研究室 40本目「小数の計算のずれ」（説明用の例）
arguments
    t (:,1) double {mustBeNonempty}
    target double {mustBeFinite}
    tolerance (1,1) double {mustBeNonnegative} = 1e-9
end

index = zeros(size(target));
for k = 1:numel(target)
    hit = find(abs(t - target(k)) <= tolerance);
    if isempty(hit)
        [~, nearest] = min(abs(t - target(k)));
        error("findTime:notFound", "時刻 %.10g が見つかりません。いちばん近いのは %.10g です。", ...
            target(k), t(nearest))
    elseif numel(hit) > 1
        error("findTime:ambiguous", "時刻 %.10g の ±%g の中に %d 個あります。許す幅をせまくしてください。", ...
            target(k), tolerance, numel(hit))
    end
    index(k) = hit;
end
end
