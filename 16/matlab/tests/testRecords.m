function tests = testRecords
%TESTRECORDS 関数が正しく動くかを確かめる自動テスト
%   このフォルダーの 1 つ上（main.m のある所）で runtests("tests") と打つ。
%
% ずんだもんmatlab研究室 16本目「構造体とセル配列」（説明用の例）
tests = functiontests(localfunctions);
end

function setupOnce(testCase)
root = fileparts(fileparts(mfilename("fullpath")));
testCase.applyFixture(matlab.unittest.fixtures.PathFixture(root));
end

function setup(testCase)
f = testCase.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture);
testCase.TestData.folder = f.Folder;
testCase.TestData.s = [makeRecord("A", 25, [10.2 9.8 10.5]) ...
    makeRecord("B", 40, [12.1 12.6 11.9 12.4], Date="2026-11-18", Note="水, 2回目")];
end

% ---- 動画に出した数 ----
function testVideoMeans(testCase)
s = testCase.TestData.s;
summary = recordsToTable(s);
verifyEqual(testCase, summary.mean, [30.5/3; 12.25], AbsTol=1e-12)
verifyEqual(testCase, summary.n, [3; 4])
verifyEqual(testCase, [s.temp], [25 40])
verifyEqual(testCase, numel([s.data]), 7)          % 角かっこでつなぐと、7 個が 1 本になる
end

function testVideoCell(testCase)
c = {'A', 25, [10.2 9.8 10.5]};
verifyClass(testCase, c(2), "cell")
verifyEqual(testCase, c{2} + 1, 26)
verifyEqual(testCase, c{3}(2), 9.8)
end

% ---- 保存して読み直すと、元と同じか ----
function testRoundTrip(testCase)
s = testCase.TestData.s;
s(3) = makeRecord("C", 60, 13.7);                  % 値が 1 個だけの記録
for type = [".mat" ".json" ".csv"]
    file = fullfile(testCase.TestData.folder, "r" + type);
    saveRecords(file, s)
    verifyEqual(testCase, loadRecords(file), s, type + " で元に戻らない")
end
end

function testRoundTripOneRecordWithMissing(testCase)
s = makeRecord("A", 25, [1 NaN 3]);                % 1 件だけで、測定値に欠けがある
for type = [".mat" ".json" ".csv"]
    file = fullfile(testCase.TestData.folder, "r" + type);
    saveRecords(file, s)
    verifyEqual(testCase, loadRecords(file), s, type + " で元に戻らない")
end
end

% ---- まちがいを見つける ----
function testCheckFindsAllProblems(testCase)
s = testCase.TestData.s;
s(2).tmp = 40;                                     % 打ちまちがい
s(2).name = "A";                                   % 同じ名前
s(1).temp = [];                                    % 空
s(1).date = "2026-13-40";                          % ない日付
p = checkRecords(s);
verifyEqual(testCase, p.record, [0; 1; 1; 2])
verifyEqual(testCase, p.field, ["tmp"; "temp"; "date"; "name"])
end

function testCheckAcceptsGoodRecords(testCase)
verifyEqual(testCase, height(checkRecords(testCase.TestData.s)), 0)
end

function testBadRecordsAreNotSaved(testCase)
s = testCase.TestData.s;
s(1).name = "";
file = fullfile(testCase.TestData.folder, "r.mat");
verifyError(testCase, @() saveRecords(file, s), "saveRecords:badRecords")
verifyFalse(testCase, isfile(file))
end

function testJsonWithLostField(testCase)
% 手で書いた JSON で、2 件目に temp がないとき
file = fullfile(testCase.TestData.folder, "hand.json");
fid = fopen(file, "w", "n", "UTF-8");
fprintf(fid, '{"records":[{"name":"A","temp":25,"data":[1,2]},{"name":"B","data":3}]}');
fclose(fid);
s = loadRecords(file);
verifyEqual(testCase, [s.name], ["A" "B"])
p = checkRecords(s);
verifyEqual(testCase, [p.record p.field], ["2" "temp"])
end

% ---- 表から作る ----
function testTableToRecords(testCase)
long = table(["B"; "A"; "B"], [40; 25; 40], [2; 1; 1], [12.6; 10.2; 12.1], ...
    VariableNames=["name" "temp" "trial" "value"]);
s = tableToRecords(long);
verifyEqual(testCase, [s.name], ["B" "A"])
verifyEqual(testCase, s(1).data, [12.1 12.6])      % trial の順
long.temp(3) = 41;
verifyError(testCase, @() tableToRecords(long), "tableToRecords:mixedTemp")
end

function testBadInput(testCase)
s = testCase.TestData.s;
verifyError(testCase, @() saveRecords("r.txt", s), "saveRecords:unknownType")
verifyError(testCase, @() tableToRecords(table(1, 2)), "tableToRecords:missingColumn")
end
