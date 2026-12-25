function tests = testGroups
%TESTGROUPS 関数が正しく動くかを確かめる自動テスト
%   このフォルダーの 1 つ上（main.m のある所）で runtests("tests") と打つ。
%
% ずんだもんmatlab研究室 30本目「条件ごとに平均を出す」（説明用の例）
tests = functiontests(localfunctions);
end

function setupOnce(testCase)
root = fileparts(fileparts(mfilename("fullpath")));
testCase.applyFixture(matlab.unittest.fixtures.PathFixture(root));
testCase.TestData.root = root;
T = [40 20 60 20 60 40 20 40 60]';                        % 動画のデータ
v = [2.0 1.0 3.2 1.2 2.9 2.3 1.1 2.1 3.0]';
sample = [1 1 1 2 2 2 1 2 1]';
testCase.TestData.T = table(T, v, sample);
end

% ---- 動画の数 ----
function testVideoNumbers(testCase)
S = summarizeByGroup(testCase.TestData.T, "T", "v");
verifyEqual(testCase, S.T, [20; 40; 60])
verifyEqual(testCase, S.average, [1.1; 2.1333; 3.0333], AbsTol=5e-5)
verifyEqual(testCase, S.sd, [0.1; 0.1528; 0.1528], AbsTol=5e-5)
verifyEqual(testCase, S.se, [0.0577; 0.0882; 0.0882], AbsTol=5e-5)
verifyEqual(testCase, S.n, [3; 3; 3])
end

function testVideoMissing(testCase)
T = testCase.TestData.T;
T.v(4) = NaN;                                             % 動画の 9:44：20 ℃の 1 回が NaN
S = summarizeByGroup(T(1:end-1, :), "T", "v");            % 動画の 8:57：60 ℃の 1 回がない
verifyEqual(testCase, S.n, [2; 3; 2])
verifyEqual(testCase, S.nMissing, [1; 0; 0])
verifyEqual(testCase, S.average([1 3]), [1.05; 3.05], AbsTol=1e-12)
end

function testVideoTwoConditions(testCase)
S = summarizeByGroup(testCase.TestData.T, ["T" "sample"], "v");
verifyEqual(testCase, [S.T S.sample], [20 1; 20 2; 40 1; 40 2; 60 1; 60 2])
verifyEqual(testCase, S.average, [1.05; 1.2; 2.0; 2.2; 3.1; 2.9], AbsTol=1e-12)
end

% ---- 信頼区間（別の計算（Python の SciPy）で求めた値とくらべる） ----
function testTQuantile(testCase)
verifyEqual(testCase, tQuantile(0.95, [1 2 4 10 1000]), [12.7062 4.3027 2.7764 2.2281 1.9623], AbsTol=5e-5)
end

function testConfidenceInterval(testCase)
S = summarizeByGroup(testCase.TestData.T, "T", "v");
verifyEqual(testCase, [S.ciLow S.ciHigh], [0.8516 1.3484; 1.7539 2.5128; 2.6539 3.4128], AbsTol=5e-5)
end

function testSingleMeasurement(testCase)
S = summarizeByGroup(table([1; 1; 2], [5; 7; 9], VariableNames=["g" "v"]), "g", "v");
verifyEqual(testCase, S.average, [6; 9])
verifyTrue(testCase, isnan(S.sd(2)) && isnan(S.ciLow(2)))
end

function testAllMissingGroup(testCase)
S = summarizeByGroup(table(["a"; "b"], [1; NaN], VariableNames=["g" "v"]), "g", "v");
verifyEqual(testCase, S.n, [1; 0])
verifyTrue(testCase, isnan(S.average(2)))
end

% ---- 測っていない組み合わせ ----
function testMissingCombination(testCase)
T = readtable(fullfile(testCase.TestData.root, "experiment.csv"), TextType="string");
M = missingCombinations(T, ["temperature" "sample"]);
verifyEqual(testCase, height(M), 1)
verifyEqual(testCase, [string(M.temperature) M.sample], ["60" "B"])
verifyEqual(testCase, height(missingCombinations(testCase.TestData.T, "T")), 0)
end

% ---- まちがった入力 ----
function testMissingColumn(testCase)
verifyError(testCase, @() summarizeByGroup(testCase.TestData.T, "ondo", "v"), "summarizeByGroup:missingColumn")
end

function testTextValue(testCase)
T = table([1; 1], ["2.0"; "x"], VariableNames=["g" "v"]);
verifyError(testCase, @() summarizeByGroup(T, "g", "v"), "summarizeByGroup:notNumeric")
end

function testEmptyCondition(testCase)
T = table([1; NaN; 1], [2; 3; 4], VariableNames=["g" "v"]);
S = verifyWarning(testCase, @() summarizeByGroup(T, "g", "v"), "summarizeByGroup:noCondition");
verifyEqual(testCase, S.average, 3)
end
