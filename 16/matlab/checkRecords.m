function problems = checkRecords(s)
%CHECKRECORDS 記録帳（構造体の配列）の、足りない所・おかしい所を全部さがす
%   problems は 1 行が 1 つの問題の表（record・field・problem）。問題がなければ 0 行。
%   record は何件目か（記録帳の全体にかかわる問題は 0）。
%
%   エラーで止めずに一覧で返すので、まとめて直せる。
%   項目の名前を打ちまちがえて s(2).tmp = 40 と書くと、エラーは出ずに tmp という項目が増える。
%   そのような「知らない項目」も見つける。
%
% ずんだもんmatlab研究室 16本目「構造体とセル配列」（説明用の例）
arguments
    s struct
end

known = ["name" "temp" "data" "date" "note"];
found = cell(0, 3);
fields = string(fieldnames(s)).';
for f = setdiff(known, fields, "stable")
    found(end+1, :) = {0, f, "項目がない"}; %#ok<AGROW>
end
for f = setdiff(fields, known, "stable")
    found(end+1, :) = {0, f, "知らない項目（打ちまちがい？）"}; %#ok<AGROW>
end

names = strings(1, numel(s));
for k = 1:numel(s)
    for f = intersect(known, fields, "stable")
        text = problemOf(f, s(k).(f));
        if text ~= ""
            found(end+1, :) = {k, f, text}; %#ok<AGROW>
        elseif f == "name"
            names(k) = string(s(k).name);
            if any(names(1:k-1) == names(k))
                found(end+1, :) = {k, f, "同じ名前が前にもある"}; %#ok<AGROW>
            end
        end
    end
end
problems = cell2table(found, VariableNames=["record" "field" "problem"]);
end

function text = problemOf(field, value)
% 1 つの項目の中身を調べて、問題を文で返す（なければ ""）
text = "";
switch field
    case "name"
        if ~isText(value) || strlength(string(value)) == 0
            text = "名前が空か、文字でない";
        end
    case "temp"
        if ~(isnumeric(value) && isscalar(value) && isfinite(value))
            text = "数 1 個でない";
        end
    case "data"
        if ~(isnumeric(value) && isvector(value))
            text = "数の並びでない";
        elseif all(isnan(value))
            text = "使える値がない";
        end
    case "date"
        if ~isText(value)
            text = "文字でない";
        elseif strlength(string(value)) > 0 && ~isDate(string(value))
            text = "yyyy-MM-dd の形でない";
        end
    case "note"
        if ~isText(value)
            text = "文字でない";
        end
end
end

function yes = isText(value)
yes = (isstring(value) && isscalar(value) && ~ismissing(value)) || ischar(value);
end

function yes = isDate(text)
yes = ~isempty(regexp(text, "^\d{4}-\d{2}-\d{2}$", "once"));
if yes
    try
        datetime(text, InputFormat="yyyy-MM-dd");
    catch                                    % 2026-13-40 のような、ない日付
        yes = false;
    end
end
end
