function tests = testRoots
%TESTROOTS 関数が正しく動くかを確かめる自動テスト
%   このフォルダーの 1 つ上（main.m のある所）で runtests("tests") と打つ。
%
% ずんだもんmatlab研究室 19本目「方程式を fzero で解く」（説明用の例）
tests = functiontests(localfunctions);
end

function setupOnce(testCase)
root = fileparts(fileparts(mfilename("fullpath")));
testCase.applyFixture(matlab.unittest.fixtures.PathFixture(root));
end

% ---- 答えを全部探す ----
function testTwoRoots(testCase)
r = findAllRoots(@(x) x^2 - 2, [-3 3]);
verifyEqual(testCase, r.x, [-1; 1]*sqrt(2), AbsTol=1e-12)
verifyEqual(testCase, r.kind, ["cross"; "cross"])
end

function testTouchingRoot(testCase)
r = findAllRoots(@(x) (x - 1)^2, [-3 3]);
verifyEqual(testCase, r.x, 1, AbsTol=1e-6)
verifyEqual(testCase, r.kind, "touch")
r = findAllRoots(@(x) x^2 + 0.01, [-3 3]);          % 0 に届かない谷は、答えではない
verifyEmpty(testCase, r)
end

function testPolesAreNotRoots(testCase)
[r, jumps] = findAllRoots(@(x) tan(x) - x, [0.5 12]);
% 答えは SciPy の brentq で、sin(x) - x*cos(x) = 0 として求めた値
verifyEqual(testCase, r.x, [4.493409457909064; 7.725251836937707; 10.904121659428903], AbsTol=1e-10)
verifyEqual(testCase, jumps, (1:2:7)'*pi/2, AbsTol=1e-6)
[r, jumps] = findAllRoots(@(x) sign(x - 0.3), [0 1]); % 段差
verifyEmpty(testCase, r)
verifyEqual(testCase, jumps, 0.3, AbsTol=1e-6)
end

function testRootOnGridIsCountedOnce(testCase)
r = findAllRoots(@(x) x, [-1 1], Points=5);         % x = 0 が、ちょうど刻みの点になる
verifyEqual(testCase, r.x, 0)
r = findAllRoots(@(x) x, [0 1]);
verifyEqual(testCase, r.kind, "edge")
end

function testNotFiniteIsReported(testCase)
r = verifyWarning(testCase, @() findAllRoots(@(x) log(x) - 1, [0 5]), "findAllRoots:notFinite");
verifyEqual(testCase, r.x, exp(1), AbsTol=1e-12)
end

function testBadInterval(testCase)
verifyError(testCase, @() findAllRoots(@(x) x, [1 0]), "findAllRoots:badInterval")
end

% ---- 回路の動作点 ----
function testVideoOperatingPoint(testCase)
[V, I] = diodeOperatingPoint(5, 1000);
verifyEqual(testCase, V, 0.5741473391899135, AbsTol=1e-12)   % ランベルトの W 関数で解いた値（SciPy）
verifyEqual(testCase, I*1e3, 4.4259, AbsTol=5e-5)
end

function testVideoSweep(testCase)
[V, I] = diodeOperatingPoint(1:10, 1000);
verifySize(testCase, V, [1 10])
verifyEqual(testCase, V([1 10]), [0.5169 0.5936], AbsTol=5e-5)
verifyEqual(testCase, I([1 10])*1e3, [0.4831 9.4064], AbsTol=5e-5)
end

function testExtremeValues(testCase)
V = diodeOperatingPoint([100; 0.01], [0.1; 1e6]);
verifyEqual(testCase, V, [0.8925955979077598; 0.009999527695405679], AbsTol=1e-12)
verifyError(testCase, @() diodeOperatingPoint(-5, 1000), "MATLAB:validators:mustBePositive")
end

function testTemperature(testCase)
[Is, Vt] = diodeAtTemperature([26.85 50 100]);
verifyEqual(testCase, Is, [1e-12 2.709000554116964e-11 8.71056161670352e-09], RelTol=1e-9)
verifyEqual(testCase, Vt(1), 0.02585, RelTol=1e-12)
V = diodeOperatingPoint(5, 1000, Is, Vt);
verifyEqual(testCase, V(2:3), [0.526884 0.423518], AbsTol=1e-6)
end
