function tests = testNames
%TESTNAMES 関数が正しく動くかを確かめる自動テスト
%   このフォルダーの 1 つ上（main.m のある所）で runtests("tests") と打つ（R2022a 以降）。
%
% ずんだもんmatlab研究室 31本目「ファイル名から条件を読む」（説明用の例）
tests = functiontests(localfunctions);
end

function setupOnce(testCase)
root = fileparts(fileparts(mfilename("fullpath")));
testCase.applyFixture(matlab.unittest.fixtures.PathFixture(root));
testCase.TestData.root = root;
testCase.TestData.template = "{material}_{temperature}C_run{run}";
testCase.TestData.numeric = ["temperature" "run"];
end

function P = parse(testCase, names)
P = parseFileNames(names, testCase.TestData.template, Numeric=testCase.TestData.numeric);
end

% ---- 動画の数 ----
function testVideoNames(testCase)
P = parse(testCase, ["sample_25C_run1.csv" "sample_40C_run2.csv" "sample_60C_run1.csv" ...
    "sample_40C_run1.csv" "blank_run1.csv"]);
verifyEqual(testCase, P.temperature, [25; 40; 60; 40; NaN])
verifyEqual(testCase, P.run, [1; 2; 1; 1; NaN])
verifyEqual(testCase, P.ok, [true; true; true; true; false])
end

function testMinusAndDecimal(testCase)
% 動画の落とし穴：'(\d+)C' だと -10.5C の「5」だけを拾う
P = parse(testCase, "sample_-10.5C_run2.csv");
verifyEqual(testCase, [P.temperature P.run], [-10.5 2])
end

% ---- 合わない名前の理由 ----
function testReasons(testCase)
P = parse(testCase, ["blank_run1.csv" "sample_25degC_run1.csv" "sample_25C_run1_old.csv" "sample_25C_run1.txt"]);
verifyFalse(testCase, any(P.ok))
verifyEqual(testCase, P.reason, ["temperature の所が数ではない"; "「C_run」がない"; ...
    "名前の終わりに、決まりにない字がある"; "拡張子が .csv ではない"])
end

function testTextMayContainUnderscore(testCase)
P = parse(testCase, "steel_plate_25C_run1.csv");
verifyEqual(testCase, P.material, "steel_plate")
end

function testSpecialCharactersInTemplate(testCase)
% 決まった字の中の . や ( ) は、正規表現の記号ではなく、その字として扱う
P = parseFileNames(["a(1.5).csv" "a(1x5).csv"], "a({v})", Numeric="v");
verifyEqual(testCase, P.ok, [true; false])
verifyEqual(testCase, P.v(1), 1.5)
end

% ---- 全部読む ----
function testReadAll(testCase)
P = parse(testCase, ["sample_25C_run1.csv" "sample_60C_run1.csv"]);
L = readAllFiles(fullfile(testCase.TestData.root, "data"), P, ["material" "temperature" "run"]);
verifyEqual(testCase, height(L), 10)
verifyEqual(testCase, mean(L.voltage_V(L.temperature == 60)), 1.1302, AbsTol=1e-12)
end

function testDifferentColumns(testCase)
f = testCase.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture);
writelines(["t,v" "0,1"], fullfile(f.Folder, "a_1C_run1.csv"))
writelines(["t,current" "0,1"], fullfile(f.Folder, "a_2C_run1.csv"))
P = parse(testCase, ["a_1C_run1.csv" "a_2C_run1.csv"]);
verifyError(testCase, @() readAllFiles(f.Folder, P, "temperature"), "readAllFiles:differentColumns")
end

% ---- まちがった使い方 ----
function testTemplateWithoutField(testCase)
verifyError(testCase, @() parseFileNames("a.csv", "sample"), "parseFileNames:badTemplate")
end

function testUnknownNumeric(testCase)
verifyError(testCase, @() parseFileNames("a.csv", "{x}", Numeric="ondo"), "parseFileNames:unknownField")
end
