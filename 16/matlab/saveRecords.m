function saveRecords(file, s)
%SAVERECORDS 記録帳を保存する。形式はファイルの名前の終わりで決まる
%   .mat   MATLAB 用。そのままの形で残る
%   .json  文字のファイル。ほかの言語でも読め、エディターで中が見える
%   .csv   1 行が 1 回の測定の表。表計算ソフトで開ける
%   おかしい所がある記録帳は、保存せずにエラーにする。
%
% ずんだもんmatlab研究室 16本目「構造体とセル配列」（説明用の例）
arguments
    file (1,1) string
    s struct {mustBeNonempty}
end

problems = checkRecords(s);
if ~isempty(problems)
    error("saveRecords:badRecords", "記録帳に %d 個の問題があります（%d 件目の %s：%s）。checkRecords で確かめてください。", ...
        height(problems), problems.record(1), problems.field(1), problems.problem(1))
end

[~, ~, extension] = fileparts(file);
switch lower(extension)
    case ".mat"
        records = s;
        save(file, "records")
    case ".json"
        content.records = s;
        fid = fopen(file, "w", "n", "UTF-8");
        if fid < 0
            error("saveRecords:cannotOpen", "%s に書けません。フォルダーがあるか確かめてください。", file)
        end
        closeFile = onCleanup(@() fclose(fid));
        fprintf(fid, "%s\n", jsonencode(content, PrettyPrint=true));
    case ".csv"
        [~, long] = recordsToTable(s);
        writetable(long, file, Encoding="UTF-8")
    otherwise
        error("saveRecords:unknownType", "「%s」では保存できません。.mat・.json・.csv のどれかにしてください。", extension)
end
end
