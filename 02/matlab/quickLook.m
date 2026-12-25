function S = quickLook(X, names, units)
%QUICKLOOK 測った数の、個数・平均・ばらつき・最大最小を 1 つの表にする
%   S = quickLook(X) は、X の列ごとに 1 行の表を返す（1 行だけの並びは、1 つの量とみなす）。
%   S = quickLook(X, names, units) で、名前と単位を付けられる。
%
%   count  使えた数の個数          missing  欠け（NaN）の個数
%   mean   平均                    std      標準偏差（n-1 で割る）
%   se     平均の標準誤差（std/√n）  median   真ん中の値（中央値）
%   欠けは飛ばして計算する。使える数が 1 個のときは、ばらつきを決められないので std・se は NaN。
%
% ずんだもんmatlab研究室 2本目「MATLABを動かしてみる」（説明用の例）
arguments
    X (:,:) double {mustBeNonempty, mustBeReal, mustBeNotInf}
    names (1,:) string = strings(1, 0)
    units (1,:) string = strings(1, 0)
end

if isrow(X)
    X = X.';                                        % 横に並べた数も、縦 1 列にそろえる
end
n = size(X, 2);
if isempty(names)
    names = "x" + (1:n);
end
if isempty(units)
    units = strings(1, n);
end
if numel(names) ~= n || numel(units) ~= n
    error("quickLook:nameCount", "列は %d 個、名前は %d 個、単位は %d 個です。", ...
        n, numel(names), numel(units))
end

count = sum(~isnan(X), 1).';
if any(count == 0)
    error("quickLook:noData", "「%s」に使える数がありません。", names(find(count == 0, 1)))
end
spread = std(X, 0, 1, "omitnan").';
spread(count < 2) = NaN;

S = table(names.', units.', count, size(X, 1) - count, mean(X, 1, "omitnan").', spread, ...
    spread./sqrt(count), median(X, 1, "omitnan").', min(X, [], 1).', max(X, [], 1).', ...
    VariableNames=["name" "unit" "count" "missing" "mean" "std" "se" "median" "min" "max"]);
end

function mustBeNotInf(X)
if any(isinf(X), "all")
    error("quickLook:infinite", "無限大（Inf）が入っています。0 で割った所がないか確かめてください。")
end
end
