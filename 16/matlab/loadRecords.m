function s = loadRecords(file)
%LOADRECORDS saveRecords で保存した .mat・.json・.csv を読んで、同じ形の記録帳に戻す
%   JSON は、読んだだけでは元と同じ形に戻らない（文字は char、並びは縦、
%   項目がそろっていないとセル配列になる）。ここで、項目の順番・型・向きをそろえる。
%   足りない項目は空で補うので、読んだ後に checkRecords で確かめる。
%
% ずんだもんmatlab研究室 16本目「構造体とセル配列」（説明用の例）
arguments
    file (1,1) string {mustBeFile}
end

[~, ~, extension] = fileparts(file);
switch lower(extension)
    case ".mat"
        content = load(file);                % 構造体で受け取ると、今ある変数を上書きしない
    case ".json"
        content = jsondecode(fileread(file, Encoding="UTF-8"));
    case ".csv"
        content.records = tableToRecords(readtable(file, TextType="string", Encoding="UTF-8"));
    otherwise
        error("loadRecords:unknownType", "「%s」は読めません。", extension)
end
if ~isstruct(content) || ~isfield(content, "records")
    error("loadRecords:noRecords", "%s に records がありません。", file)
end

raw = content.records;
if isstruct(raw)
    raw = num2cell(raw);                     % 1 件ずつの箱に分けて、同じ手順でそろえる
end
known = ["name" "temp" "data" "date" "note"];
for k = numel(raw):-1:1
    r = raw{k};
    for f = known(~isfield(r, known))
        r.(f) = "";
    end
    extra = setdiff(string(fieldnames(r)).', known, "stable");
    if ~isempty(extra)
        warning("loadRecords:extraField", "%d 件目の知らない項目（%s）は読みません。", k, join(extra, "、"))
    end
    t = struct();
    for f = known
        value = r.(f);
        if ischar(value) || (isempty(value) && ismember(f, ["name" "date" "note"]))
            value = string(value);
            if isempty(value)
                value = "";
            end
        elseif f == "data" && isnumeric(value)
            value = reshape(value, 1, []);   % 横 1 列にそろえる
        end
        t.(f) = value;
    end
    s(k) = t;
end
end
