function tests = testCooling
%TESTCOOLING 関数が正しく動くかを確かめる自動テスト
%   このフォルダーの 1 つ上（main.m のある所）で runtests("tests") と打つ。
%   関数を書きかえたら、もう一度動かして、全部「成功」になるか見る。
%
% ずんだもんmatlab研究室 8本目「ファイルをまとめて処理」（説明用の例）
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

% ---- 答えがわかっているデータで確かめる ----
function testRecordedAndInterpolatedTime(testCase)
[a, b] = timeToReach([0 5 10], [90 70 50], 60);
verifyEqual(testCase, a, 10)
verifyEqual(testCase, b, 7.5, AbsTol=1e-12)
end

function testNeverReached(testCase)
[a, b] = timeToReach([0 5 10], [90 80 70], 60);
verifyTrue(testCase, isnan(a) && isnan(b))
end

function testAlreadyBelowAtStart(testCase)
[a, b] = timeToReach([2 5], [50 40], 60);
verifyEqual(testCase, [a b], [2 2])
end

function testFitRecoversKnownValues(testCase)
t = (0:2:40)';
r = fitCooling(t, 25 + 65*exp(-t/12), 25);
verifyEqual(testCase, r.T0, 90, AbsTol=1e-3)
verifyEqual(testCase, r.tau, 12, AbsTol=1e-3)
verifyLessThan(testCase, r.rmse, 1e-3)
end

% ---- 動画の 4 つのカップ（時定数は、別の計算（Python の SciPy）で求めた値と比べる） ----
function testVideoData(testCase)
names    = ["glass" "mug" "paper" "steel"];
lastTemp = [32 36 35 71];
tRecord  = [10 15 10 NaN];
tInterp  = [7.8571 10.5 9.2308 NaN];
tau      = [12.898 16.840 15.399 85.194];
for k = 1:4
    D = readCoolingFile(fullfile(testCase.TestData.root, "data", names(k) + ".csv"));
    [a, b] = timeToReach(D.time, D.temp, 60);
    r = fitCooling(D.time, D.temp, 25);
    verifyEqual(testCase, D.temp(end), lastTemp(k))
    verifyEqual(testCase, a, tRecord(k))
    verifyEqual(testCase, b, tInterp(k), AbsTol=1e-4)
    verifyEqual(testCase, r.tau, tau(k), AbsTol=2e-3)
end
end

% ---- 形のおかしいファイル ----
function testSortsAndDropsMissing(testCase)
writelines(["time,temp" "10,50" "0,90" "5,"  "15,45" "20,40"], testCase.TestData.file)
D = verifyWarning(testCase, @() readCoolingFile(testCase.TestData.file), "readCoolingFile:missingValue");
verifyEqual(testCase, D.time, [0; 10; 15; 20])
verifyEqual(testCase, D.temp, [90; 50; 45; 40])
end

function testExtraColumnsAndOrder(testCase)
writelines(["temp,note,time" "90,a,0" "70,b,5" "50,c,10"], testCase.TestData.file)
D = readCoolingFile(testCase.TestData.file);
verifyEqual(testCase, D.time, [0; 5; 10])
verifyEqual(testCase, D.temp, [90; 70; 50])
end

function testMissingColumn(testCase)
writelines(["time,ondo" "0,90" "5,70" "10,50"], testCase.TestData.file)
verifyError(testCase, @() readCoolingFile(testCase.TestData.file), "readCoolingFile:missingColumn")
end

function testDuplicateTime(testCase)
writelines(["time,temp" "0,90" "5,70" "5,69" "10,50"], testCase.TestData.file)
verifyError(testCase, @() readCoolingFile(testCase.TestData.file), "readCoolingFile:duplicateTime")
end

function testBelowRoomTemperature(testCase)
verifyError(testCase, @() fitCooling([0 5 10], [90 50 20], 25), "fitCooling:belowRoom")
end
