function P = parseFileNames(names, template, options)
%PARSEFILENAMES 名前の付け方の決まりにそって、ファイル名から条件を取り出す
%   P = parseFileNames(names, "{material}_{temperature}C_run{run}", Numeric=["temperature" "run"])
%   template の { } が取り出す条件の名前で、そのほかの字は、名前の中に同じ字があるかを確かめる。
%   Numeric に書いた条件は数（マイナス・小数もよい）として、ほかは文字として読む。
%   Extension は拡張子（既定は ".csv"）。
%
%   P は 1 行が 1 ファイルの表。列は file・それぞれの条件・ok（決まりに合ったか）・
%   reason（合わなかった理由）。合わない名前では、数の条件は NaN、文字の条件は "" になる。
%
% ずんだもんmatlab研究室 31本目「ファイル名から条件を読む」（説明用の例）
arguments
    names (:,1) string {mustBeNonempty}
    template (1,1) string
    options.Numeric (1,:) string = strings(1, 0)
    options.Extension (1,1) string = ".csv"
end
[tokens, fixed] = regexp(template, '\{(\w+)\}', 'tokens', 'split');
fields = string([tokens{:}]);
if isempty(fields) || numel(unique(fields)) < numel(fields)
    error("parseFileNames:badTemplate", "template には、ちがう名前の { } を 1 つ以上書いてください。")
end
if ~all(ismember(options.Numeric, fields))
    error("parseFileNames:unknownField", "template にない条件が Numeric に入っています：%s", ...
        join(setdiff(options.Numeric, fields), "、"))
end

% 決まりを「決まった字 → 条件 → 決まった字 → …」の部品に分けて、正規表現にする
n = numel(fields);
part  = strings(1, 2*n + 1);
label = strings(1, 2*n + 1);
part(1:2:end)  = regexptranslate("escape", fixed);
label(1:2:end) = "「" + fixed + "」がない";
for k = 1:n
    if ismember(fields(k), options.Numeric)
        part(2*k)  = "([+-]?\d+(?:\.\d+)?)";
        label(2*k) = fields(k) + " の所が数ではない";
    else
        part(2*k)  = "(.+?)";
        label(2*k) = fields(k) + " の所に字がない";
    end
end

m = numel(names);
ok = false(m, 1);
reason = strings(m, 1);
values = strings(m, n);
for i = 1:m
    if ~endsWith(names(i), options.Extension)
        reason(i) = "拡張子が " + options.Extension + " ではない";
        continue
    end
    stem = extractBefore(names(i), strlength(names(i)) - strlength(options.Extension) + 1);
    tok = regexp(stem, "^" + join(part, "") + "$", "tokens", "once");
    if isempty(tok)
        reason(i) = whyNot(stem, part, label);
    else
        ok(i) = true;
        values(i, :) = tok;
    end
end

P = table(names, VariableNames="file");
for k = 1:n
    if ismember(fields(k), options.Numeric)
        P.(fields(k)) = str2double(values(:, k));
    else
        P.(fields(k)) = values(:, k);
    end
end
P.ok = ok;
P.reason = reason;
end

function text = whyNot(stem, part, label)
% 部品を前から 1 つずつ足していき、初めて合わなくなった所を理由にする
for k = 1:numel(part)
    if part(k) ~= "" && isempty(regexp(stem, "^" + join(part(1:k), ""), "once"))
        text = label(k);
        return
    end
end
text = "名前の終わりに、決まりにない字がある";
end
