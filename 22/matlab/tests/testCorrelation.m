function tests = testCorrelation
%TESTCORRELATION 関数が正しく動くかを確かめる自動テスト
%   このフォルダーの 1 つ上（main.m のある所）で runtests("tests") と打つ。
%
% ずんだもんmatlab研究室 22本目「散布図と相関係数」（説明用の例）
tests = functiontests(localfunctions);
end

function setupOnce(testCase)
root = fileparts(fileparts(mfilename("fullpath")));
testCase.applyFixture(matlab.unittest.fixtures.PathFixture(root));
testCase.TestData.D = readtable(fullfile(root, "data", "solar.csv"));
end

% ---- 動画の数 ----
function testVideoNumbers(testCase)
C = correlationTable(testCase.TestData.D);
verifyEqual(testCase, C.r, [0.9972; 0.9772; 0.9793], AbsTol=5e-5)
end

function testVideoOutlier(testCase)
D = testCase.TestData.D;
D.power(8) = 40;
verifyEqual(testCase, correlationTable(D).r(1), 0.9048, AbsTol=5e-5)
L = leaveOneOut(D.irradiance, D.power);
verifyEqual(testCase, L.index(1), 8)
verifyEqual(testCase, L.rWithout(1), 0.9972208138, AbsTol=1e-9)
end

% ---- 別の計算（Python の SciPy）で求めた値と比べる ----
function testIntervalAndP(testCase)
C = correlationTable(testCase.TestData.D);
verifyEqual(testCase, C.low,  [0.991340686829; 0.930877305558; 0.937084738993], AbsTol=1e-10)
verifyEqual(testCase, C.high, [0.999095749839; 0.992580085753; 0.993265742702], AbsTol=1e-10)
verifyEqual(testCase, C.p, [4.988665e-16; 3.977696e-10; 2.138587e-10], RelTol=1e-5)
end

function testSpearman(testCase)
C = correlationTable(testCase.TestData.D);           % 気温には同じ値があるので、順位の平均も確かめられる
verifyEqual(testCase, C.rho, [1; 0.977622147195; 0.977622147195], AbsTol=1e-10)
verifyEqual(testCase, C.pRho, [0; 3.498429e-10; 3.498429e-10], AbsTol=1e-15)
end

function testPartial(testCase)
D = testCase.TestData.D;
[r, p] = partialCorrelation(D.power, D.temperature, D.irradiance);
verifyEqual(testCase, [r p], [0.304073876735 0.290531807190], AbsTol=1e-9)
end

function testBootstrap(testCase)
D = testCase.TestData.D;
[low, high] = bootstrapCorrelation(D.irradiance, D.power);
verifyEqual(testCase, [low high], [0.9950 0.9990], AbsTol=5e-4)
[a, b] = bootstrapCorrelation(D.irradiance, D.power);    % 同じ Seed なら同じ答え
verifyEqual(testCase, [a b], [low high])
end

% ---- 答えがわかっている例 ----
function testPerfectLine(testCase)
x = (1:6)';
C = correlationTable(table(x, -2*x + 1, VariableNames=["x" "y"]));
verifyEqual(testCase, [C.r C.low C.high C.rho], [-1 -1 -1 -1], AbsTol=1e-7)
end

function testUShape(testCase)
x = (-5:5)';
C = correlationTable(table(x, x.^2, VariableNames=["x" "y"]));
verifyEqual(testCase, [C.r C.rho C.p], [0 0 1], AbsTol=1e-12)
end

function testCurvedButRising(testCase)
% 曲がっていても、ずっと上がる関係なら順位相関は 1
x = (1:10)';
C = correlationTable(table(x, exp(x), VariableNames=["x" "y"]));
verifyEqual(testCase, C.rho, 1, AbsTol=1e-12)
verifyLessThan(testCase, C.r, 0.8)
end

function testUnitDoesNotMatter(testCase)
D = testCase.TestData.D;
E = D;
E.power = E.power/1000;                              % W → kW
verifyEqual(testCase, correlationTable(E).r, correlationTable(D).r, AbsTol=1e-12)
end

% ---- 欠けた値と、まちがった入力 ----
function testMissingPairs(testCase)
D = testCase.TestData.D;
D.temperature(3) = NaN;
C = correlationTable(D);
verifyEqual(testCase, C.n, [15; 14; 14])             % 気温の入る組だけ 1 つ減る
verifyEqual(testCase, C.r(1), 0.9972, AbsTol=5e-5)
end

function testErrors(testCase)
verifyError(testCase, @() correlationTable(table((1:3)', (2:4)')), "correlationTable:tooFewPairs")
verifyError(testCase, @() correlationTable(table((1:5)')), "correlationTable:notNumeric")
verifyError(testCase, @() leaveOneOut(1:5, 1:4), "leaveOneOut:size")
verifyError(testCase, @() partialCorrelation(1:5, 1:5, (1:4)'), "partialCorrelation:size")
end
