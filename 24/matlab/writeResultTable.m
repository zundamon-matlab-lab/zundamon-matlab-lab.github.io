function text = writeResultTable(cells, options)
%WRITERESULTTABLE 文字のマス目を、使う場所に合わせた形の表に書き出す
%   text = writeResultTable(cells, Format="latex", Align=["l" "r"], File="table.tex")
%     Format  "text"      画面・メモ用。幅をそろえる
%             "csv"       表計算ソフト用。カンマを含むマスは " で囲む
%             "markdown"  レポートのノートや GitHub 用
%             "latex"     論文用の tabular
%     Align   列ごとの寄せ方（"l" 左、"r" 右）。File を書くと、UTF-8 で保存する。
%     Caption・Label は LaTeX の題と参照の名前。Bom=true は、CSV を Excel で開いて
%     日本語が化けるときに使う（ファイルの頭に UTF-8 の印を付ける）。
%
%   Markdown の | や、LaTeX の % & _ などは、そのまま文字として出るように直す。
%
% ずんだもんmatlab研究室 24本目「fprintf と sprintf」（説明用の例）
arguments
    cells (:,:) string {mustBeNonempty}
    options.Format (1,1) string {mustBeMember(options.Format, ["text" "csv" "markdown" "latex"])} = "text"
    options.Align (1,:) string {mustBeMember(options.Align, ["l" "r"])} = repmat("l", 1, 0)
    options.File (1,1) string = ""
    options.Caption (1,1) string = ""
    options.Label (1,1) string = ""
    options.Bom (1,1) logical = false
end

n = size(cells, 2);
align = options.Align;
if isempty(align)
    align = repmat("l", 1, n);
elseif numel(align) ~= n
    error("writeResultTable:alignCount", "列は %d 個、寄せ方は %d 個です。", n, numel(align))
end

switch options.Format
    case "text"
        rows = join(padCells(cells, align), "  ", 2);
        rule = string(repmat('-', 1, max(displayWidth(rows))));
        rows = [rows(1); rule; rows(2:end)];
    case "csv"
        quote = contains(cells, ["," """" newline]);
        cells(quote) = """" + replace(cells(quote), """", """""") + """";
        rows = join(cells, ",", 2);
    case "markdown"
        body = join(padCells(replace(cells, "|", "\|"), align), " | ", 2);
        marks = replace(align, ["l" "r"], [":---" "---:"]);
        rows = "| " + [body(1); join(marks, " | "); body(2:end)] + " |";
    case "latex"
        body = join(escapeLatex(cells), " & ", 2) + " \\";
        rows = ["\begin{tabular}{" + join(align, "") + "}"; "\hline"; body(1); "\hline"; ...
                body(2:end); "\hline"; "\end{tabular}"];
        if options.Caption ~= ""
            rows = ["\begin{table}[tb]"; "\centering"; ...
                "\caption{" + escapeLatex(options.Caption) + "}"; ...
                "\label{" + options.Label + "}"; rows; "\end{table}"];
        end
end
text = join(rows, newline);

if options.File ~= ""
    fid = fopen(options.File, "w", "n", "UTF-8");
    if fid < 0
        error("writeResultTable:cannotOpen", "%s に書けません。フォルダーがあるか確かめてください。", options.File)
    end
    closeFile = onCleanup(@() fclose(fid));
    if options.Bom
        fprintf(fid, "%s", char(65279));            % UTF-8 の印（BOM）
    end
    fprintf(fid, "%s\n", text);                     % 中身は %s で渡す。書式の所に直接入れると、% や \ が化ける
end
end

function cells = padCells(cells, align)
% 列ごとに、いちばん長いマスに合わせて空白を足す
for k = 1:size(cells, 2)
    w = displayWidth(cells(:, k));
    for i = 1:size(cells, 1)
        space = string(repmat(' ', 1, max(w) - w(i)));
        if align(k) == "r"
            cells(i, k) = space + cells(i, k);
        else
            cells(i, k) = cells(i, k) + space;
        end
    end
end
end

function w = displayWidth(text)
% 画面での幅。漢字・かな・全角の記号は 2 文字ぶんに数える（fprintf の %8s は 1 文字と数えるので、ずれる）
w = zeros(numel(text), 1);
for i = 1:numel(text)
    code = double(char(text(i)));
    wide = (code >= 11904 & code <= 42191) | (code >= 44032 & code <= 55203) | ...
           (code >= 63744 & code <= 64255) | (code >= 65281 & code <= 65376);
    w(i) = numel(code) + nnz(wide);
end
end

function text = escapeLatex(text)
% LaTeX で特別な意味をもつ文字を、そのまま出る書き方に直す（\ は最初に、別の印へよけておく）
mark = string(char(1));
text = replace(text, "\", mark);
text = replace(text, ["{" "}" "%" "&" "_" "#" "$"], ["\{" "\}" "\%" "\&" "\_" "\#" "\$"]);
text = replace(text, ["^" "~"], ["\textasciicircum{}" "\textasciitilde{}"]);
text = replace(text, ["±" "×" "℃" "Ω" "μ" "—"], ...
    ["$\pm$" "$\times$" "$^{\circ}$C" "$\Omega$" "$\mu$" "---"]);
text = replace(text, mark, "\textbackslash{}");
end
