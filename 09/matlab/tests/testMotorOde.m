function tests = testMotorOde
%TESTMOTORODE 関数が正しく動くかを確かめる自動テスト
%   このフォルダーの 1 つ上（main.m のある所）で runtests("tests") と打つ。
%
% ずんだもんmatlab研究室 9本目「微分方程式を ode45 で解く」（説明用の例）
tests = functiontests(localfunctions);
end

function setupOnce(testCase)
import matlab.unittest.fixtures.PathFixture
testCase.applyFixture(PathFixture(fileparts(fileparts(mfilename("fullpath")))));
end

% ---- 動画の数 ----
function testVideoFinalValues(testCase)
run = simulateMotor(motorModel, 10, 3);
verifyEqual(testCase, run.data.i(end), 5.010, AbsTol=2e-3)     % 動画は、許容値が既定（1e-3）のときの値
verifyEqual(testCase, run.data.w(end), 49.90, AbsTol=5e-3)
end

function testVideoPeakCurrent(testCase)
m = motorModel;
run = simulateMotor(m, 10, 3);
verifyEqual(testCase, run.peak.i, 8.94, AbsTol=0.01)
verifyEqual(testCase, run.peak.t, 0.17, AbsTol=0.01)
top = exactMotor(m, 10, run.peak.t);
rate = m.rhs(10, [top.i; top.w]);
verifyEqual(testCase, rate(1), 0, AbsTol=1e-2)          % てっぺんでは、電流の増え方が 0
end

% ---- 式で書ける答えとくらべる ----
function testAgainstMatrixExponential(testCase)
m = motorModel(R=2, L=0.01, K=0.05, J=2e-4, b=1e-4);
run = simulateMotor(m, 6, 0.5, RelTol=1e-8);
truth = exactMotor(m, 6, run.data.t);
verifyEqual(testCase, run.data.i, truth.i, AbsTol=1e-5)
verifyEqual(testCase, run.data.w, truth.w, AbsTol=1e-4)
end

function testSteadyState(testCase)
m = motorModel;
[i, w] = m.steady(10);
verifyEqual(testCase, [i w], [5 50], RelTol=1e-12)
end

function testCoastingFromInitialState(testCase)
m = motorModel;
run = simulateMotor(m, 0, 2, InitialState=[0; 50], RelTol=1e-8);
truth = exactMotor(m, 0, 2, [0; 50]);
verifyEqual(testCase, run.data.w(end), truth.w, AbsTol=1e-5)
verifyEqual(testCase, run.energy.error, 0, AbsTol=1e-5)
end

% ---- 確かめの道具 ----
function testEnergyBalance(testCase)
run = simulateMotor(motorModel, 10, 3, RelTol=1e-8);
verifyEqual(testCase, run.energy.error, 0, AbsTol=1e-5)
verifyEqual(testCase, run.energy.kinetic, 0.5*0.01*run.data.w(end)^2, RelTol=1e-12)
end

function testSmallerToleranceIsCloser(testCase)
T = checkTolerance(motorModel, 10, 3, [1e-3 1e-8]);
verifyLessThan(testCase, T.w_maxError_rad_s(2), T.w_maxError_rad_s(1)/100)
verifyGreaterThan(testCase, T.steps(2), T.steps(1))
end

function testStopAtSpeed(testCase)
run = simulateMotor(motorModel, 10, 3, WatchSpeed=30, StopAtSpeed=true);
verifyEqual(testCase, run.data.w(end), 30, AbsTol=1e-6)
verifyEqual(testCase, run.data.t(end), run.reachTime)
end

function testSpeedNeverReached(testCase)
run = simulateMotor(motorModel, 10, 3, WatchSpeed=60);
verifyTrue(testCase, isnan(run.reachTime))
end

function testVoltageFunction(testCase)
a = simulateMotor(motorModel, 10, 1);
b = simulateMotor(motorModel, @(t) 10, 1);
verifyEqual(testCase, b.data.w(end), a.data.w(end), RelTol=1e-12)
end

function testStiffSolverAgrees(testCase)
m = motorModel(L=5e-5);
a = simulateMotor(m, 10, 0.5, Solver="ode45",  RelTol=1e-6);
b = simulateMotor(m, 10, 0.5, Solver="ode15s", RelTol=1e-6);
verifyEqual(testCase, a.data.w(end), b.data.w(end), RelTol=1e-4)
verifyLessThan(testCase, b.steps, a.steps/10)
end

% ---- まちがった入力 ----
function testNegativeInductance(testCase)
verifyError(testCase, @() motorModel(L=-1), "MATLAB:validators:mustBePositive")
end

function testUnknownSolver(testCase)
verifyError(testCase, @() simulateMotor(motorModel, 10, 3, Solver="ode99"), "MATLAB:validators:mustBeMember")
end
