function M = missingCombinations(T, groups)
%MISSINGCOMBINATIONS 条件の組み合わせのうち、1 行も測定がないものを表にする
%   それぞれの条件の列に出てくる値を全部組み合わせて、T にないものを返す。
%   平均の表には、測っていない組み合わせは出てこないので、見落としに気づくために使う。
%
% ずんだもんmatlab研究室 30本目「条件ごとに平均を出す」（説明用の例）
arguments
    T table
    groups (1,:) string {mustBeNonempty}
end
have = unique(rmmissing(T(:, groups)));
combos = unique(have(:, 1));
for g = groups(2:end)
    next = unique(have(:, g));
    a = repelem((1:height(combos))', height(next));        % いまの組み合わせ × 次の条件の値
    b = repmat((1:height(next))', height(combos), 1);
    combos = [combos(a, :) next(b, :)];
end
M = setdiff(combos, have);
end
