function [D, info] = loadMeasurements(file, columns, options)
%LOADMEASUREMENTS 測定データの CSV から、使う列だけを読んで表にする
%   D = loadMeasurements(file, columns) は、見出しが columns と同じ列を、その順番で読む。
%   columns の 1 つ目は、時間などの横軸。見出しの行は自動で探すので、
%   その上に測定日やメモの行があってもよい。
%   D = loadMeasurements(file, columns, Names=…, Units=…) で、表の列の名前と単位を決める。
%   区切りがタブのファイルは、Delimiter=sprintf("\t") を付ける。
%
%   ・数にできない欄（空欄・「-」・文字）は NaN にする。行は消さない。
%   ・横軸が NaN の行は取り除き、横軸の小さい順に並べる。
%   ・文字コード（UTF-8 か Shift_JIS）は、ファイルの中身から決める。
%   info は読んだときのようす：encoding（文字コード）・headerLine（見出しの行）・
%   nDropped（取り除いた行の数）・nMissing（2 列目からの、列ごとの NaN の数）。
%
% ずんだもんmatlab研究室 5本目「データを読み込んでグラフに」（説明用の例）
arguments
    file (1,1) string {mustBeFile}
    columns (1,:) string {mustBeNonempty}
    options.Names (1,:) string = columns
    options.Units (1,:) string = strings(1, numel(columns))
    options.Delimiter (1,1) string = ","
end
if numel(columns) < 2 || numel(options.Names) ~= numel(columns) || numel(options.Units) ~= numel(columns)
    error("loadMeasurements:sizeMismatch", ...
        "columns は 2 つ以上（横軸と値）、Names と Units は columns と同じ数にしてください。")
end

[lines, info.encoding] = readText(file);
info.headerLine = findHeader(lines, columns, options.Delimiter);

opts = detectImportOptions(file, FileType="text", NumHeaderLines=info.headerLine-1, ...
    Delimiter=options.Delimiter, Encoding=info.encoding, VariableNamingRule="preserve");
opts.VariableNamesLine = info.headerLine;
opts.DataLines = [info.headerLine+1 Inf];
opts = setvartype(opts, columns, "double");      % 数にできない文字は NaN になる
opts.SelectedVariableNames = columns;
D = readtable(file, opts);
D = D(:, columns);                               % 頼んだ順番にそろえる
D.Properties.VariableNames = options.Names;
D.Properties.VariableUnits = options.Units;
D.Properties.VariableDescriptions = columns;     % もとの見出しも残しておく

noX = isnan(D{:, 1});
info.nDropped = nnz(noX);
D = sortrows(D(~noX, :), 1);
if height(D) == 0
    error("loadMeasurements:noData", "%s に、横軸（%s）が数の行がありません。", file, columns(1))
end
if any(diff(D{:, 1}) == 0)
    warning("loadMeasurements:duplicateX", "横軸（%s）が同じ行があります。", columns(1))
end
info.nMissing = sum(isnan(D{:, 2:end}), 1);
end

function [lines, encoding] = readText(file)
% UTF-8 として読めない字があると、char(65533) に置きかわる。そのときは Shift_JIS で読み直す
encoding = "UTF-8";
lines = readlines(file, Encoding=encoding);
if any(contains(lines, char(65533)))
    encoding = "Shift_JIS";
    lines = readlines(file, Encoding=encoding);
end
lines = erase(lines, char(65279));               % 先頭に付くことのある目印（BOM）を取る
end

function row = findHeader(lines, columns, delimiter)
% 見出しがいちばん多くそろっている行を探す
hits = zeros(numel(lines), 1);
for k = 1:numel(lines)
    hits(k) = nnz(ismember(columns, headings(lines(k), delimiter)));
end
[best, row] = max(hits);
if best < numel(columns)
    lost = columns(~ismember(columns, headings(lines(row), delimiter)));
    error("loadMeasurements:missingColumn", ...
        "見出しが見つかりません：%s（つづり・空白・全角と半角を確かめてください）", join(lost, "、"))
end
end

function h = headings(line, delimiter)
h = strip(erase(split(line, delimiter), """"));
end
