function tests = testLoad
%TESTLOAD 関数が正しく動くかを確かめる自動テスト
%   このフォルダーの 1 つ上（main.m のある所）で runtests("tests") と打つ（R2022a 以降）。
%
% ずんだもんmatlab研究室 5本目「データを読み込んでグラフに」（説明用の例）
tests = functiontests(localfunctions);
end

function setupOnce(testCase)
root = fileparts(fileparts(mfilename("fullpath")));
testCase.applyFixture(matlab.unittest.fixtures.PathFixture(root));
testCase.TestData.root = root;
end

function setup(testCase)
f = testCase.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture);
testCase.TestData.file = fullfile(f.Folder, "sample.csv");
end

% ---- 動画の数 ----
function testVideoFirstHalf(testCase)
D = loadMeasurements(fullfile(testCase.TestData.root, "coffee.csv"), ["time" "temp"]);
verifyEqual(testCase, sum(D.temp), 396)
verifyEqual(testCase, diff(D.temp)', [-17 -12 -10 -6 -5 -4])
S = summarizeSeries(D);
verifyEqual(testCase, S.n, 7)
verifyEqual(testCase, S.average, 56.5714, AbsTol=5e-5)
verifyEqual(testCase, [S.highest S.atHighest S.lowest S.atLowest], [90 0 36 30])
verifyEqual(testCase, [S.steepest S.steepestFrom], [-3.4 0], AbsTol=1e-12)    % 5 分で 17 度
end

function testVideoSecondHalf(testCase)
D = loadMeasurements(fullfile(testCase.TestData.root, "coffee2.csv"), ["time" "open" "lid"]);
verifyEqual(testCase, D{D.time == 30, ["open" "lid"]}, [36 48])
verifyEqual(testCase, (D.lid - D.open)', [0 7 10 12 12 12 12])
end

% ---- メモの行・日本語の見出し・欠けのある CSV ----
function testMemoFile(testCase)
file = fullfile(testCase.TestData.root, "coffee_memo.csv");
[D, info] = loadMeasurements(file, ["時間 [分]" "ふたなし [℃]" "ふたあり [℃]"], ...
    Names=["time" "open" "lid"], Units=["min" "degC" "degC"]);
verifyEqual(testCase, info.headerLine, 4)
verifyEqual(testCase, info.encoding, "UTF-8")
verifyEqual(testCase, info.nMissing, [0 1])
verifyEqual(testCase, D.open', [90 73 61 51 45 40 36])
verifyEqual(testCase, D.lid', [90 80 NaN 63 57 52 48])
verifyEqual(testCase, string(D.Properties.VariableUnits), ["min" "degC" "degC"])
end

function testShiftJis(testCase)
% 日本語の Excel が「CSV（コンマ区切り）」で保存するときの文字コード
fid = fopen(testCase.TestData.file, "w", "n", "Shift_JIS");
fprintf(fid, "%s\n", ["装置,表面の温度計" "時間,温度" "0,20.5" "1,21.5"]);
fclose(fid);
[D, info] = loadMeasurements(testCase.TestData.file, ["時間" "温度"]);
verifyEqual(testCase, info.encoding, "Shift_JIS")
verifyEqual(testCase, D{:, :}, [0 20.5; 1 21.5])
end

function testTextBecomesMissing(testCase)
writelines(["t,v" "0,1.5" "1,測定エラー" "2," "3,4.5"], testCase.TestData.file)
[D, info] = loadMeasurements(testCase.TestData.file, ["t" "v"]);
verifyEqual(testCase, D.v, [1.5; NaN; NaN; 4.5])
verifyEqual(testCase, info.nMissing, 2)
end

function testColumnOrderSortAndDrop(testCase)
writelines(["v,note,t" "30,c,2" "10,a,0" "99,x," "20,b,1"], testCase.TestData.file)
[D, info] = loadMeasurements(testCase.TestData.file, ["t" "v"]);
verifyEqual(testCase, D{:, :}, [0 10; 1 20; 2 30])
verifyEqual(testCase, info.nDropped, 1)
end

function testTabSeparated(testCase)
tab = sprintf("\t");
writelines(["t" "0" "1"] + tab + ["v" "5" "6"], testCase.TestData.file)
D = loadMeasurements(testCase.TestData.file, ["t" "v"], Delimiter=tab);
verifyEqual(testCase, D.v, [5; 6])
end

% ---- まちがった入力 ----
function testMissingColumn(testCase)
writelines(["time,ondo" "0,90"], testCase.TestData.file)
verifyError(testCase, @() loadMeasurements(testCase.TestData.file, ["time" "temp"]), ...
    "loadMeasurements:missingColumn")
end

function testNoData(testCase)
writelines(["time,temp" "a,90" "b,80"], testCase.TestData.file)
verifyError(testCase, @() loadMeasurements(testCase.TestData.file, ["time" "temp"]), ...
    "loadMeasurements:noData")
end

function testDuplicateX(testCase)
writelines(["time,temp" "0,90" "5,80" "5,79"], testCase.TestData.file)
D = verifyWarning(testCase, @() loadMeasurements(testCase.TestData.file, ["time" "temp"]), ...
    "loadMeasurements:duplicateX");
S = summarizeSeries(D);
verifyEqual(testCase, S.steepest, -2)            % 同じ時刻の 2 点は、速さの計算に使わない
end

function testAllMissingColumn(testCase)
S = summarizeSeries(table([0; 1], [NaN; NaN], VariableNames=["t" "v"]));
verifyEqual(testCase, [S.n S.nMissing], [0 2])
verifyTrue(testCase, isnan(S.average))
end

function testHiddenPoints(testCase)
D = table([0; 1; 2], [5; 50; 500], VariableNames=["t" "v"]);
fig = verifyWarning(testCase, @() plotSeries(D, YLim=[0 100]), "plotSeries:outOfRange");
close(fig)
end
