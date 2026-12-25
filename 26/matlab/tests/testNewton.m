function tests = testNewton
%TESTNEWTON 関数が正しく動くかを確かめる自動テスト
%   このフォルダーの 1 つ上（main.m のある所）で runtests("tests") と打つ。
%
% ずんだもんmatlab研究室 26本目「while で収束するまで繰り返す」（説明用の例）
tests = functiontests(localfunctions);
end

function setupOnce(testCase)
root = fileparts(fileparts(mfilename("fullpath")));
testCase.applyFixture(matlab.unittest.fixtures.PathFixture(root));
testCase.TestData.f  = @(V) (5 - V)/1000 - 1e-12*expm1(V/0.02585);      % 動画の回路
testCase.TestData.df = @(V) -1/1000 - 1e-12/0.02585*exp(V/0.02585);
testCase.TestData.V  = 0.5741473391899135;       % ランベルトの W 関数で解いた値（SciPy）
end

% ---- 動画の数 ----
function testSquareRootOfTwo(testCase)
[x, r] = newtonSolve(@(x) x^2 - 2, 1, Jacobian=@(x) 2*x, Damping=false);
verifyEqual(testCase, x, sqrt(2), AbsTol=1e-14)
verifyEqual(testCase, r.iterations, 5)
verifyEqual(testCase, r.history.x(2:4), [1.5; 1.4167; 1.4142], AbsTol=5e-5)
end

function testDiodeFromVideo(testCase)
d = testCase.TestData;
[x, r] = newtonSolve(d.f, 0.6, Jacobian=d.df, Damping=false);
verifyEqual(testCase, x, d.V, AbsTol=1e-12)
verifyEqual(testCase, r.iterations, 6)
[x, r] = newtonSolve(d.f, 0, Jacobian=d.df, Damping=false);
verifyEqual(testCase, r.reason, "maxIterations")
verifyEqual(testCase, x, 3.7333, AbsTol=5e-5)
[x, r] = newtonSolve(d.f, 0, Jacobian=d.df, Damping=false, MaxIterations=200);
verifyEqual(testCase, r.iterations, 177)
verifyEqual(testCase, x, d.V, AbsTol=1e-12)
end

% ---- 行きすぎを直す ----
function testDampingHelps(testCase)
d = testCase.TestData;
[x, r] = newtonSolve(d.f, 0, Jacobian=d.df);
verifyEqual(testCase, x, d.V, AbsTol=1e-12)
verifyLessThan(testCase, r.iterations, 20)
verifyLessThan(testCase, max(diff(r.history.normF(1:end-2))), 0)        % |f| が毎回小さくなる
[x, r] = newtonSolve(@atan, 2);
verifyTrue(testCase, r.converged)
verifyEqual(testCase, x, 0, AbsTol=1e-10)
end

% ---- 未知数が 2 つ ----
function testCircleAndHyperbola(testCase)
f = @(x) [x(1)^2 + x(2)^2 - 4; x(1)*x(2) - 1];
x = newtonSolve(f, [2; 0.3]);
verifyEqual(testCase, x, [sqrt(6) + sqrt(2); sqrt(6) - sqrt(2)]/2, AbsTol=1e-12)
end

function testTwoDiodes(testCase)
f = @(v) [(5 - v(1))/1000 - (v(1) - v(2))/100 - 1e-12*expm1(v(1)/0.02585)
          (v(1) - v(2))/100 - 1e-10*expm1(v(2)/0.02585)];
x = newtonSolve(f, [0; 0]);
verifyEqual(testCase, x, [0.56446361; 0.42521202], AbsTol=1e-8)         % SciPy の root で解いた値
end

function testLinearNeedsTwoSteps(testCase)
A = [2 1 -1; -3 -1 2; -2 1 2];                                          % 13 本目の 3 本の式
b = [8; -11; -3];
[x, r] = newtonSolve(@(x) A*x - b, zeros(3, 1), Jacobian=@(x) A);
verifyEqual(testCase, x, [2; 3; -1], AbsTol=1e-12)
verifyEqual(testCase, r.iterations, 2)                                  % 1 回で着き、2 回目で動かないと確かめる
end

function testNumericalJacobian(testCase)
J = numericalJacobian(@(x) [x(1)^2*x(2); sin(x(1)) + exp(x(2))], [1; 2]);
verifyEqual(testCase, J, [4 1; cos(1) exp(2)], AbsTol=1e-8)
end

% ---- うまくいかないときの理由 ----
function testReasons(testCase)
[~, r] = newtonSolve(@(x) x^2 - 2, 0, Jacobian=@(x) 2*x);
verifyEqual(testCase, r.reason, "singular")
[~, r] = newtonSolve(@(x) x^2 + 1, 0.7);
verifyFalse(testCase, r.converged)
[~, r] = newtonSolve(@(x) sqrt(x) + x - 0.01, 4, Jacobian=@(x) 0.5/sqrt(x) + 1, Damping=false);
verifyEqual(testCase, r.reason, "notFinite")                            % マイナスへ飛んで、複素数になる
verifyWarning(testCase, @() newtonSolve(@(x) x^2 + 1, 0.7), "newtonSolve:notConverged");
end

function testBadInputs(testCase)
verifyError(testCase, @() newtonSolve(@(x) [x; x], 1), "newtonSolve:sizeMismatch")
verifyError(testCase, @() newtonSolve(@(x) log(x), 0), "newtonSolve:badStart")
end
