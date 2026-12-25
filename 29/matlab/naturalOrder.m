function idx = naturalOrder(names)
%NATURALORDER 名前の中の数を数として比べて、run2 が run10 より前に来る順番を返す
%   idx = naturalOrder(["run1" "run10" "run2"]) は [1 3 2]。
%   names(idx) で並べ替える。大文字と小文字は区別しない。同じなら、もとの順番のまま。
%
%   やり方：名前の中の数の頭に 0 を足して、けたをそろえてから、文字として並べる。
%   数は 0 以上の整数とみなす（「-5」の - は区切りの文字、「1.10」は 1 と 10 の 2 つの数として扱う）。
%
% ずんだもんmatlab研究室 29本目「sort で並べ替える」（説明用の例）
arguments
    names string {mustBeNonmissing}
end

[numbers, words] = arrayfun(@(s) regexp(s, "\d+", "match", "split"), lower(names(:)), UniformOutput=false);
numbers = cellfun(@(x) regexprep(x, "^0+(?=\d)", ""), numbers, UniformOutput=false);   % run02 と run2 は同じ数
all_ = [numbers{:}];
if isempty(all_)
    width_ = 1;
else
    width_ = max(strlength(all_));                  % いちばん長い数のけた
end
key = strings(numel(names), 1);
for k = 1:numel(names)
    part = pad(numbers{k}, width_, "left", "0");
    key(k) = join(reshape([words{k}; part ""], 1, []), "");
end
[~, idx] = sort(key);
idx = reshape(idx, size(names));
end
