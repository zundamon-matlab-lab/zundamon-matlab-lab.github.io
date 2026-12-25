function [cells, align] = tableToCells(T, options)
%TABLETOCELLS 表（table）を、見せるための文字のマス目に直す
%   [cells, align] = tableToCells(T, Uncertain=["mean" "se"])
%   cells は文字列の行列。1 行目が見出し、2 行目からが中身。
%   align は列ごとの寄せ方（文字の列は "l" 左、数の列は "r" 右）。
%
%   見出しは、T の VariableDescriptions（なければ列の名前）と VariableUnits（単位）から作る。
%   Uncertain に [値の列 不確かさの列] を書くと、「10.17 ± 0.20」の 1 列にまとめる
%   （何組もあるときは、1 行に 1 組ずつ書く）。Digits は不確かさの有効数字。
%   そのほかの数の列は、全部が整数ならそのまま、小数があれば有効数字 4 けたにする。
%
% ずんだもんmatlab研究室 24本目「fprintf と sprintf」（説明用の例）
arguments
    T table {mustBeNonempty}
    options.Uncertain (:,2) string = strings(0, 2)
    options.Digits (1,1) double = 2
end

names = string(T.Properties.VariableNames);
lost = setdiff(options.Uncertain(:), names);
if ~isempty(lost)
    error("tableToCells:missingColumn", "列がありません：%s", join(lost, "、"))
end
heads = names;
if ~isempty(T.Properties.VariableDescriptions)
    given = string(T.Properties.VariableDescriptions);
    heads(given ~= "") = given(given ~= "");
end
units = strings(1, width(T));
if ~isempty(T.Properties.VariableUnits)
    units = string(T.Properties.VariableUnits);
end

cells = strings(height(T) + 1, 0);
align = strings(1, 0);
for k = 1:width(T)
    if ismember(names(k), options.Uncertain(:, 2))
        continue                                    % 不確かさの列は、値の列といっしょに出す
    end
    x = T.(names(k));
    head = heads(k);
    pair = find(options.Uncertain(:, 1) == names(k), 1);
    if ~isempty(pair)
        partner = options.Uncertain(pair, 2);
        [v, e] = formatUncertain(x, T.(partner), Digits=options.Digits);
        body = v + " ± " + e;
        head = head + " ± " + heads(names == partner);
    elseif isnumeric(x)
        body = formatNumbers(x);
    else
        body = string(x);
    end
    body(ismissing(body)) = "—";
    if units(k) ~= ""
        head = head + " [" + units(k) + "]";
    end
    cells(:, end+1) = [head; body(:)]; %#ok<AGROW>
    if isnumeric(x)
        align(end+1) = "r"; %#ok<AGROW>
    else
        align(end+1) = "l"; %#ok<AGROW>
    end
end
end

function body = formatNumbers(x)
good = isfinite(x);
if all(x(good) == round(x(good)))
    form = "%d";
else
    form = "%.4g";
end
body = repmat("—", size(x));
body(good) = compose(form, x(good));
end
