function D = parsePasted(text)
%PARSEPASTED 表計算ソフトやノートから貼り付けた文字を、数の表に直す
%   D = parsePasted(text) は、改行で行、タブ・カンマ・空白のどれかで列に分ける。
%   コピーしたものをそのまま使うときは D = parsePasted(clipboard("paste"))。
%
%   D.X        数の行列。欠けている所・数にできない所は NaN
%   D.names    列の名前（1 行目が見出しのとき。なければ x1, x2, …）
%   D.units    単位（見出しが「電圧 [V]」の形のとき）
%   D.skipped  数にできなかった文字の一覧（row・column・text の表）
%
%   全角の数字・記号・空白は、半角に直してから読む。空のマス・「-」・NaN・N/A は欠けとみなす。
%   見出しに空白が入るときは、列をタブかカンマで区切る。
%
% ずんだもんmatlab研究室 2本目「MATLABを動かしてみる」（説明用の例）
arguments
    text (:,1) string {mustBeNonmissing}
end

rows = splitlines(toHalfWidth(join(text, newline)));
rows = rows(strlength(strtrim(rows)) > 0);         % 空の行は飛ばす
if isempty(rows)
    error("parsePasted:empty", "貼り付けた文字が空です。")
end

tab = sprintf("\t");
if any(contains(rows, tab))                         % 区切りの文字を決める
    cells = arrayfun(@(r) split(r, tab).', rows, UniformOutput=false);
elseif any(contains(rows, ","))
    cells = arrayfun(@(r) split(r, ",").', rows, UniformOutput=false);
else
    cells = arrayfun(@(r) split(regexprep(strtrim(r), "\s+", " "), " ").', rows, UniformOutput=false);
end
count = cellfun(@numel, cells);
if any(count ~= count(1))
    k = find(count ~= count(1), 1);
    error("parsePasted:raggedRows", "%d 行目は %d 列、1 行目は %d 列です。列の数をそろえてください。", ...
        k, count(k), count(1))
end
C = strtrim(vertcat(cells{:}));

isBlank = ismember(upper(C), ["" "-" "--" "NAN" "N/A" "NA"]);
X = str2double(C);
X(imag(X) ~= 0) = NaN;                              % 「5i」のような文字は数とみなさない
X = real(X);

n = size(C, 2);
D.names = "x" + (1:n);
D.units = strings(1, n);
if size(C, 1) > 1 && all(isnan(X(1, :)) & ~isBlank(1, :))   % 1 行目が見出し
    for k = 1:n
        part = regexp(C(1, k), "^(.*?)\s*[\[(](.*)[\])]$", "tokens", "once");
        if isempty(part)
            D.names(k) = C(1, k);
        else
            D.names(k) = part(1);
            D.units(k) = part(2);
        end
    end
    C(1, :) = [];  X(1, :) = [];  isBlank(1, :) = [];
end

lost = isnan(X) & ~isBlank;
[row, column] = find(lost);
D.X = X;
D.skipped = table(row(:), column(:), reshape(C(lost), [], 1), VariableNames=["row" "column" "text"]);
if ~isempty(row)
    warning("parsePasted:notNumber", "数にできない文字が %d 個ありました（例：「%s」）。欠け（NaN）にします。", ...
        numel(row), D.skipped.text(1))
end
end

function s = toHalfWidth(s)
code = double(char(s));
hit = code >= 65281 & code <= 65374;                % 全角の英数字と記号
code(hit) = code(hit) - 65248;
code(code == 12288) = 32;                           % 全角の空白
code(ismember(code, [8208 8209 8211 8722])) = 45;   % 見た目の似たマイナス
s = string(char(code));
end
