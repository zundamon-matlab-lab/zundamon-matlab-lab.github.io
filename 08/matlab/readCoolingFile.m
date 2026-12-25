function D = readCoolingFile(file, options)
%READCOOLINGFILE 時間と温度の CSV を読み、形を確かめて表で返す
%   D = readCoolingFile(file) は、time と temp の列を読み、時間の順に並べた
%   表 D（変数 time・temp）を返す。
%   D = readCoolingFile(file, TimeColumn="t", ValueColumn="T") で列の名前を変えられる。
%
%   欠けた行は、警告を出して取り除く。次のときはエラーにする。
%     列がない／使える点が 3 つより少ない／同じ時刻が 2 回ある
%
% ずんだもんmatlab研究室 8本目「ファイルをまとめて処理」（説明用の例）
arguments
    file (1,1) string {mustBeFile}
    options.TimeColumn  (1,1) string = "time"
    options.ValueColumn (1,1) string = "temp"
end

wanted = [options.TimeColumn options.ValueColumn];
opts = detectImportOptions(file, VariableNamingRule="preserve");
missingColumns = setdiff(wanted, string(opts.VariableNames), "stable");
if ~isempty(missingColumns)
    error("readCoolingFile:missingColumn", "列がありません：%s", join(missingColumns, "、"))
end
opts = setvartype(opts, wanted, "double");   % 数にできない文字は NaN になる
opts.SelectedVariableNames = wanted;
D = readtable(file, opts);
D = D(:, wanted);                            % 列の順番を time・temp にそろえる
D.Properties.VariableNames = ["time" "temp"];
D.Properties.VariableUnits = ["min" "degC"];

bad = any(~isfinite(D{:, :}), 2);
if any(bad)
    warning("readCoolingFile:missingValue", "%s：欠けている %d 行を除きました。", file, nnz(bad))
    D(bad, :) = [];
end
if height(D) < 3
    error("readCoolingFile:tooFewPoints", "使える点が %d 個しかありません。", height(D))
end
D = sortrows(D, "time");
if any(diff(D.time) == 0)
    error("readCoolingFile:duplicateTime", "同じ時刻が 2 回以上あります。")
end
end
