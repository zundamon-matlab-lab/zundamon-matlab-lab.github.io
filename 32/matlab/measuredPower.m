function [P, S] = measuredPower(V, I, options)
%MEASUREDPOWER 測った電圧と電流から、1 回ごとの電力をまとめて計算する
%   P = measuredPower(V, I) は、同じ番目どうしをかけた電力を、縦の並びで返す。
%   [P, S] = measuredPower(V, I, Limit=0.5) の S は、まとめの表。
%     n, total, mean, max   回数、電力値の合計、平均、最大
%     nOver, rateOver       Limit より大きかった回数と割合
%
%   V と I は、横の並びでも縦の並びでもよい。arguments の (:,1) が縦にそろえるので、
%   「横 × 縦」で 5×5 の表になってしまうまちがいが起きない。
%
% ずんだもんmatlab研究室 32本目「for を使わずにまとめて計算」（説明用の例）
arguments
    V (:,1) double
    I (:,1) double
    options.Limit (1,1) double = 0.5
end

if numel(V) ~= numel(I)
    error("measuredPower:sizeMismatch", "電圧が %d 個、電流が %d 個です。同じ回の値をそろえてください。", ...
        numel(V), numel(I))
end
P = V.*I;
over = P > options.Limit;                    % 大きい所が 1、ほかが 0
S = table(numel(P), sum(P), mean(P), max(P), nnz(over), mean(over), ...
    VariableNames=["n" "total" "mean" "max" "nOver" "rateOver"]);
end
