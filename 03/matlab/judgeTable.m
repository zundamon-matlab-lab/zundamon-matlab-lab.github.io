function J = judgeTable(T, limits, options)
%JUDGETABLE 測定の表を、項目ごとの下限・上限で判定して、理由つきの表にする
%   J = judgeTable(T, limits)
%     T       1 行が 1 試料。sample の列と、項目の列（数）をもつ表
%     limits  1 行が 1 項目。item・label・lower・upper・unit の列をもつ表
%             （上限・下限がない所は空にしておく）
%   J は 1 行が 1 測定。sample・item・value・lower・upper・code・reason の列をもつ。
%
%   Method="loop" は for と if で 1 つずつ、"vector"（既定）はまとめて比べる。
%   答えは同じで、テストで確かめている。
%
% ずんだもんmatlab研究室 3本目「繰り返しと条件分岐」（説明用の例）
arguments
    T table
    limits table
    options.Method (1,1) string {mustBeMember(options.Method, ["loop" "vector"])} = "vector"
end

requireColumns(limits, ["item" "label" "lower" "upper" "unit"], "上限・下限の表")
requireColumns(T, ["sample"; limits.item], "測定の表")
lower = limits.lower;   lower(isnan(lower)) = -Inf;
upper = limits.upper;   upper(isnan(upper)) = Inf;
if any(lower > upper)
    error("judgeTable:badLimits", "「%s」の下限が上限より大きいです。", limits.item(find(lower > upper, 1)))
end

nSample = height(T);
nItem = height(limits);
V = zeros(nSample, nItem);                  % 行：試料、列：項目
for j = 1:nItem
    column = T.(limits.item(j));
    if ~isnumeric(column)
        error("judgeTable:notNumber", "「%s」の列に、数でないものが入っています。", limits.item(j))
    end
    V(:, j) = column;
end

if options.Method == "loop"
    code = strings(nSample, nItem);
    for i = 1:nSample
        for j = 1:nItem
            code(i, j) = judgeValue(V(i, j), lower(j), upper(j));
        end
    end
else
    code = repmat("ok", nSample, nItem);
    code(V < lower.') = "low";              % 横 1 列に直した下限と、列ごとに比べる
    code(V > upper.') = "high";
    code(isnan(V)) = "missing";
end

% 試料 1 の全項目、試料 2 の全項目、… の順に、縦 1 列へ並べる
[j, i] = ndgrid(1:nItem, 1:nSample);
i = i(:);
j = j(:);
at = sub2ind([nSample nItem], i, j);
J = table(string(T.sample(i)), limits.item(j), V(at), lower(j), upper(j), code(at), ...
    VariableNames=["sample" "item" "value" "lower" "upper" "code"]);
J.reason = strings(height(J), 1);
for k = 1:height(J)
    J.reason(k) = describe(J(k, :), limits.label(j(k)), limits.unit(j(k)));
end
end

function text = describe(row, label, unit)
% 判定の記号を、読んでわかる文に直す（switch：1 つの値を、いくつかの候補とくらべる）
switch row.code
    case "ok"
        text = "";
    case "low"
        text = label + " " + row.value + " " + unit + " は、下限 " + row.lower + " " + unit + " より小さい";
    case "high"
        text = label + " " + row.value + " " + unit + " は、上限 " + row.upper + " " + unit + " より大きい";
    case "missing"
        text = label + "を測っていない";
    otherwise
        error("judgeTable:unknownCode", "知らない判定です：%s", row.code)
end
end

function requireColumns(T, names, what)
lost = setdiff(names, string(T.Properties.VariableNames), "stable");
if ~isempty(lost)
    error("judgeTable:missingColumn", "%sに列がありません：%s", what, join(lost, "、"))
end
end
