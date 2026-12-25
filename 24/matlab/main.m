%% 結果の表を、画面・Excel・Markdown・LaTeX の形で書き出す（MATLAB 用・本格版。説明用の例）
% ずんだもんmatlab研究室 24本目「fprintf と sprintf」
%
%   1. 測った値から、平均と標準誤差の表を作る（見出しの言葉と単位も、表に持たせる）
%   2. 不確かさに合わせてけたをそろえ、「10.17 ± 0.20」の形の文字にする
%   3. 同じ表を、4 つの形（文字・CSV・Markdown・LaTeX）で書き出す
%   4. 番号のけたをそろえた名前で、試料ごとの値を保存する
%
% 使い方：このフォルダーを現在のフォルダーにして main と打つ。
%         自分の結果で使うときは、下の「設定」を書きかえる。
% 必要なもの：MATLAB R2021a 以降。追加のツールボックスは使わない。

clearvars
close all

%% 設定（値は 20 本目と同じ 3 つの試料。平均が 10.17・12.25・11.08 になる）
names = ["A" "B" "C"];
data  = {[10.2 9.8 10.5], ...
         [12.1 12.6 11.9 12.4], ...
         [11.0 11.3 10.8 11.1 11.2]};
quantity     = "平均";                  % 見出しの言葉
unit         = "N";                     % 単位（説明用に付けた）
digits       = 2;                       % 不確かさを、有効数字何けたで出すか
caption      = "3つの試料の平均と標準誤差";
label        = "tab:samples";           % LaTeX で参照するときの名前
resultFolder = "results";               % 結果を入れるフォルダー

%% 1. 表を作る
n  = cellfun(@numel, data).';
m  = cellfun(@mean, data).';
se = cellfun(@std, data).' ./ sqrt(n);
T = table(names.', m, se, n, VariableNames=["name" "mean" "se" "n"]);
T.Properties.VariableDescriptions = ["試料" quantity "標準誤差" "回数"];
T.Properties.VariableUnits = ["" unit unit ""];
disp("そのまま表示した表（けたが多い）")
disp(T)

%% 2. けたをそろえて、文字のマス目に直す
[cells, align] = tableToCells(T, Uncertain=["mean" "se"], Digits=digits);

%% 3. 4 つの形で書き出す
if ~isfolder(resultFolder)
    mkdir(resultFolder)
end
formats    = ["text" "csv" "markdown" "latex"];
extensions = [".txt" ".csv" ".md" ".tex"];
for k = 1:numel(formats)
    file = fullfile(resultFolder, "table" + extensions(k));
    text = writeResultTable(cells, Format=formats(k), Align=align, File=file, ...
        Caption=caption, Label=label, Bom=(formats(k) == "csv"));
    fprintf("---- %s（%s）\n%s\n", formats(k), file, text)
end
% 計算の続きに使う数は、丸めた表ではなく、もとの数のまま残す
writetable(T, fullfile(resultFolder, "values.csv"), Encoding="UTF-8")

%% 4. 試料ごとの値を、番号つきの名前で保存する
files = numberedNames(names);
for k = 1:numel(files)
    fid = fopen(fullfile(resultFolder, files(k)), "w", "n", "UTF-8");
    if fid < 0
        error("main:cannotOpen", "%s に書けません。", files(k))
    end
    fprintf(fid, "trial,value\n");
    fprintf(fid, "%d,%.4f\n", [1:numel(data{k}); data{k}]);   % 2 行の並び。列ごとに 1 行ずつ書かれる
    fclose(fid);
    fprintf("保存しました：%s\n", fullfile(resultFolder, files(k)))
end
