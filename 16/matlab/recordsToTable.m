function [summary, long] = recordsToTable(s)
%RECORDSTOTABLE 記録帳（構造体の配列）を、2 通りの表に直す
%   summary  1 行が 1 試料。回数・平均・標準偏差つき（レポートに貼る表）
%   long     1 行が 1 回の測定。trial は何回目か（表計算ソフトやほかのプログラムに渡す形）
%   測った回数が試料ごとに違っても、long の形なら欠けのない表になる。
%
% ずんだもんmatlab研究室 16本目「構造体とセル配列」（説明用の例）
arguments
    s struct {mustBeNonempty}
end

s = s(:);
name = string({s.name}).';                  % 1 つの項目を、縦に並べて取り出す
temp = [s.temp].';
date = string({s.date}).';
note = string({s.note}).';
data = cellfun(@(x) x(:), {s.data}.', UniformOutput=false);   % 長さが違うので、セル配列のまま

n      = cellfun(@(x) nnz(~isnan(x)), data);
mean_  = cellfun(@(x) mean(x, "omitnan"), data);
std_   = cellfun(@(x) std(x, "omitnan"), data);
std_(n < 2) = NaN;                          % 1 回だけでは、ばらつきは決められない
summary = table(name, temp, n, mean_, std_, date, note, ...
    VariableNames=["name" "temp" "n" "mean" "std" "date" "note"]);

count = cellfun(@numel, data);
who   = repelem((1:numel(s)).', count, 1);  % 何件目の記録か（回数だけ、縦にくり返す）
trial = cell2mat(arrayfun(@(c) (1:c).', count, UniformOutput=false));
long  = table(name(who), temp(who), trial, vertcat(data{:}), date(who), note(who), ...
    VariableNames=["name" "temp" "trial" "value" "date" "note"]);
end
