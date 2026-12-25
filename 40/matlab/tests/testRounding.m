function tests = testRounding
%TESTROUNDING 関数が正しく動くかを確かめる自動テスト
%   このフォルダーの 1 つ上（main.m のある所）で runtests("tests") と打つ。
%
% ずんだもんmatlab研究室 40本目「小数の計算のずれ」（説明用の例）
tests = functiontests(localfunctions);
end

function setupOnce(testCase)
root = fileparts(fileparts(mfilename("fullpath")));
testCase.applyFixture(matlab.unittest.fixtures.PathFixture(root));
end

% ---- 動画の数 ----
function testVideoNumbers(testCase)
verifyFalse(testCase, 0.1 + 0.2 == 0.3)
verifyEqual(testCase, (0.1 + 0.2) - 0.3, 5.5511e-17, AbsTol=5e-22)
verifyEqual(testCase, (1e16 + 1) - 1e16, 0)
verifyEqual(testCase, [eps eps(1000) eps(1e6)], [2.2204e-16 1.1369e-13 1.1642e-10], RelTol=1e-4)
verifyEqual(testCase, 1 - cos(1e-8), 0)
s = 0;
for k = 1:1e6
    s = s + 0.1;
end
verifyEqual(testCase, s, 100000.0000013329, AbsTol=1e-10)
end

% ---- くらべる ----
function testIsClose(testCase)
verifyTrue(testCase, isClose(0.1 + 0.2, 0.3))
verifyEqual(testCase, isClose([1 2 3], [1 2.1 3 + 1e-12]), [true false true])
verifyTrue(testCase, isClose(1000, 1001, RelTol=0.01))
verifyFalse(testCase, isClose(1000, 1001, RelTol=1e-4))
end

function testNearZeroNeedsAbsTol(testCase)
r = (0.1 + 0.2) - 0.3;                       % 本当は 0 のはずの答え
verifyFalse(testCase, isClose(r, 0))
verifyTrue(testCase, isClose(r, 0, AbsTol=1e-12))
end

function testSpecialValues(testCase)
verifyEqual(testCase, isClose([Inf -Inf Inf NaN 1], [Inf Inf 1 NaN Inf]), [true false false false false])
end

function testUlpDistance(testCase)
verifyEqual(testCase, ulpDistance(0.1 + 0.2, 0.3), 1)
verifyEqual(testCase, ulpDistance([1 1 0], [1 1 + 3*eps -0]), [0 3 0])
verifyEqual(testCase, ulpDistance(-1, -1 - 2*eps), 2)
tiny = realmin*eps;                          % 0 のとなりの数
verifyEqual(testCase, ulpDistance(-tiny, tiny), 2)
verifyEqual(testCase, ulpDistance(single(1), single(1) + eps("single")), 1)
verifyError(testCase, @() ulpDistance(1, single(1)), "ulpDistance:type")
end

% ---- 時刻 ----
function testFindTime(testCase)
t = 0:0.1:1;
verifyEmpty(testCase, find(t == 0.3))
verifyEqual(testCase, findTime(t, 0.3), 4)
verifyEqual(testCase, findTime(t, [0 0.3 1]), [1 4 11])
end

function testFindTimeErrors(testCase)
verifyError(testCase, @() findTime(0:0.1:1, 0.35), "findTime:notFound")
verifyError(testCase, @() findTime(0:0.1:1, 0.35, 0.06), "findTime:ambiguous")
end

% ---- 足し算 ----
function testCompensatedSum(testCase)
verifyEqual(testCase, compensatedSum(repmat(0.1, 1e6, 1)), 1e5)
verifyEqual(testCase, compensatedSum([1 1e100 1 -1e100]), 2)     % 順に足すだけだと 0 になる
verifyEqual(testCase, compensatedSum([]), 0)
end

% ---- 2 次方程式 ----
function testQuadratic(testCase)
verifyEqual(testCase, stableQuadratic(1, -3, 2), [1 2])
verifyEqual(testCase, stableQuadratic(2, 0, -8), [-2 2])
verifyEqual(testCase, stableQuadratic(1, 0, 0), [0 0])
x = stableQuadratic(1, 1e8, 1);
verifyEqual(testCase, x, [-1e8 -1e-8], RelTol=1e-15)
x = stableQuadratic(1, -1e8, 1);
verifyEqual(testCase, x, [1e-8 1e8], RelTol=1e-15)
end

function testQuadraticErrors(testCase)
verifyError(testCase, @() stableQuadratic(1, 1, 1), "stableQuadratic:noRealRoot")
verifyError(testCase, @() stableQuadratic(0, 1, 1), "MATLAB:validators:mustBeNonzero")
end
