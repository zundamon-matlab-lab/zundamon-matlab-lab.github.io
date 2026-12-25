function tests = testSpread
%TESTSPREAD 関数が正しく動くかを確かめる自動テスト
%   このフォルダーの 1 つ上（main.m のある所）で runtests("tests") と打つ。
%
% ずんだもんmatlab研究室 17本目「測った値のばらつき」（説明用の例）
tests = functiontests(localfunctions);
end

function setupOnce(testCase)
root = fileparts(fileparts(mfilename("fullpath")));
testCase.applyFixture(matlab.unittest.fixtures.PathFixture(root));
D = readtable(fullfile(root, "data", "voltage.csv"));
testCase.TestData.x = D.voltage;
end

% ---- 動画の数 ----
function testVideoNumbers(testCase)
S = describeData(testCase.TestData.x);
verifyEqual(testCase, S.n, 20)
verifyEqual(testCase, S.mean, 5.002, AbsTol=1e-12)
verifyEqual(testCase, S.std, 0.0154, AbsTol=5e-5)
verifyEqual(testCase, S.se, 0.0034, AbsTol=5e-5)
verifyEqual(testCase, S.max - S.min, 0.06, AbsTol=1e-12)
end

% ---- 別の計算（Python の SciPy）で求めた値と比べる ----
function testTTable(testCase)
verifyEqual(testCase, tCritical(0.95, [1 2 5 19 100]), ...
    [12.706204736 4.302652730 2.570581836 2.093024054 1.983971519], RelTol=1e-8)
verifyEqual(testCase, tCritical(0.99, 10), 3.169272673, RelTol=1e-8)
verifyEqual(testCase, tCritical(0.95, 1e6), 1.959966357, RelTol=1e-8)
end

function testIntervals(testCase)
S = describeData(testCase.TestData.x);
verifyEqual(testCase, [S.meanLow S.meanHigh], [4.994781422248 5.009218577752], AbsTol=1e-10)
verifyEqual(testCase, [S.stdLow S.stdHigh], [0.01172968 0.02252762], AbsTol=1e-8)
end

function testRequiredCount(testCase)
s = std(testCase.TestData.x);
verifyEqual(testCase, requiredCount(s, [0.01 0.005 0.003 0.002 0.001]), [12 39 104 231 917])
end

% ---- 決まりごと ----
function testRequiredCountIsSmallest(testCase)
% その回数なら足り、1 回少ないと足りない
n = requiredCount(1, 0.3, 0.9);
width = @(k) tCritical(0.9, k - 1)/sqrt(k);
verifyLessThanOrEqual(testCase, width(n), 0.3)
verifyGreaterThan(testCase, width(n - 1), 0.3)
end

function testBootstrapIsRepeatable(testCase)
x = testCase.TestData.x;
a = describeData(x, Seed=1);
rand(1, 5);                                  % ほかで乱数を使っても、答えは変わらない
b = describeData(x, Seed=1);
verifyEqual(testCase, a, b)
verifyEqual(testCase, [a.bootLow a.bootHigh], [4.9955 5.0085], AbsTol=5e-4)
end

function testCoverage(testCase)
C = simulateCoverage(20, 50000);
verifyEqual(testCase, C.hit, [0.950; 0.935; 0.670], AbsTol=0.008)
end

function testRowOrColumn(testCase)
x = testCase.TestData.x;
verifyEqual(testCase, describeData(x'), describeData(x))
end

% ---- 欠け・飛び離れた値・まちがった入力 ----
function testMissingValues(testCase)
S = describeData([5.01 4.99 NaN 5.02]);
verifyEqual(testCase, [S.n S.nMissing], [3 1])
verifyEqual(testCase, S.std, 0.0153, AbsTol=5e-5)
end

function testOutliers(testCase)
x = testCase.TestData.x;
verifyEmpty(testCase, findOutliers(x))
x(8) = 5.30;
T = findOutliers(x);
verifyEqual(testCase, T.index, 8)
verifyEqual(testCase, find(isoutlier(x)), T.index)   % 基本の関数 isoutlier と同じ決まり
end

function testErrors(testCase)
verifyError(testCase, @() describeData([1 2 NaN]), "describeData:tooFewValues")
verifyError(testCase, @() findOutliers([1 1 1 1 2]), "findOutliers:zeroSpread")
verifyError(testCase, @() requiredCount(0, 1), "MATLAB:validators:mustBePositive")
end
