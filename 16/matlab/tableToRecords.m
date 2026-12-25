function s = tableToRecords(long)
%TABLETORECORDS 1 行が 1 回の測定の表から、記録帳（構造体の配列）を作る
%   表には name・temp・trial・value の列がいる（date・note はあれば使う）。
%   同じ name の行を 1 件にまとめ、trial の順に並べる。
%
% ずんだもんmatlab研究室 16本目「構造体とセル配列」（説明用の例）
arguments
    long table {mustBeNonempty}
end

columns = string(long.Properties.VariableNames);
lost = setdiff(["name" "temp" "trial" "value"], columns, "stable");
if ~isempty(lost)
    error("tableToRecords:missingColumn", "列がありません：%s", join(lost, "、"))
end
for f = setdiff(["date" "note"], columns, "stable")
    long.(f) = strings(height(long), 1);
end

long.name = string(long.name);
names = unique(long.name, "stable");        % 出てきた順番のまま、重なりをなくす
for k = numel(names):-1:1                   % 後ろから入れると、配列の大きさが 1 回で決まる
    part = sortrows(long(long.name == names(k), :), "trial");
    if numel(unique(part.temp)) > 1
        error("tableToRecords:mixedTemp", ...
            "「%s」に、違う温度の行がまざっています。別の名前に分けてください。", names(k))
    end
    s(k) = makeRecord(names(k), part.temp(1), part.value.', ...
        Date=clean(part.date(1)), Note=clean(part.note(1)));
end
end

function text = clean(text)
text = string(text);
text(ismissing(text)) = "";                 % CSV の空のマスは missing になるので、空の文字に直す
end
