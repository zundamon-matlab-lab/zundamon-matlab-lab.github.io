function L = readAllFiles(folder, P, fields)
%READALLFILES 条件の表にそって CSV を全部読み、条件の列を付けた 1 つの長い表にする
%   P は parseFileNames の表（読めた行だけ）。fields は、付ける条件の列の名前。
%   返す表は「file・条件・CSV の列」で、CSV の 1 行が 1 行になる。
%   この形なら、条件ごとの平均（30本目）や、条件でしぼる計算（6本目）にそのまま使える。
%
% ずんだもんmatlab研究室 31本目「ファイル名から条件を読む」（説明用の例）
arguments
    folder (1,1) string {mustBeFolder}
    P table {mustBeNonempty}
    fields (1,:) string
end
parts = cell(height(P), 1);
for k = 1:height(P)
    D = readtable(fullfile(folder, P.file(k)), VariableNamingRule="preserve");
    if k == 1
        columns = string(D.Properties.VariableNames);
    elseif ~isequal(string(D.Properties.VariableNames), columns)
        error("readAllFiles:differentColumns", "%s の列が、%s の列（%s）とちがいます。", ...
            P.file(k), P.file(1), join(columns, "、"))
    end
    parts{k} = [repmat(P(k, ["file" fields]), height(D), 1) D];
end
L = vertcat(parts{:});
end
