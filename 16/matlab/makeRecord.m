function record = makeRecord(name, temp, data, options)
%MAKERECORD 実験 1 回ぶんの記録を、決まった項目の構造体で作る
%   record = makeRecord("A", 25, [10.2 9.8 10.5])
%   record = makeRecord("A", 25, [10.2 9.8 10.5], Date="2026-11-20", Note="予備実験")
%     name 試料の名前、temp 温度 [℃]、data 測った値（何個でもよい）
%     Date 測った日（yyyy-MM-dd）、Note メモ
%
%   いつも同じ項目・同じ順番で作るので、s(end+1) = makeRecord(…) で記録帳に足していける。
%   項目を増やすときは、この関数と checkRecords・recordsToTable・tableToRecords を直す。
%
% ずんだもんmatlab研究室 16本目「構造体とセル配列」（説明用の例）
arguments
    name (1,1) string {mustBeNonzeroLengthText}
    temp (1,1) double {mustBeFinite}
    data (1,:) double {mustBeNonempty}
    options.Date (1,1) string = ""
    options.Note (1,1) string = ""
end

record.name = name;
record.temp = temp;
record.data = data;
record.date = options.Date;
record.note = options.Note;
end
