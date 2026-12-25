function tests = testMotorModel
%TESTMOTORMODEL モデルと関数が正しく動くかを確かめる自動テスト
%   このフォルダーの 1 つ上（main.m のある所）で runtests("tests") と打つ。
%
% ずんだもんmatlab研究室 4本目「Simulinkってなに？」（説明用の例）
tests = functiontests(localfunctions);
end

function setupOnce(testCase)
import matlab.unittest.fixtures.PathFixture
import matlab.unittest.fixtures.WorkingFolderFixture
testCase.assumeNotEmpty(ver("simulink"), "Simulink が必要なテスト")
testCase.applyFixture(PathFixture(fileparts(fileparts(mfilename("fullpath")))));
testCase.applyFixture(WorkingFolderFixture);          % できたモデルは、一時フォルダーに置く
buildMotorModel("test_brake", Folder=".");
buildMotorModel("test_free", Folder=".", Brake=false);
end

function teardownOnce(~)
close_system(["test_brake" "test_free"], 0)
end

% ---- 動画の数 ----
function testWithoutBrake(testCase)
r = runMotorModel("test_free", motorParameters, 10);
verifyEqual(testCase, r.w(end), 1000, RelTol=1e-9)
end

function testWithBrake(testCase)
r = runMotorModel("test_brake", motorParameters, 10);
verifyEqual(testCase, r.t([1 end]), [0; 10])
verifyEqual(testCase, r.w(end), 100*(1 - exp(-10)), AbsTol=1e-2)
end

function testHeavier(testCase)
p = motorParameters(Inertia=0.02);
r = runMotorModel("test_brake", p, 10);
verifyEqual(testCase, r.w(end), 99.3262, AbsTol=1e-2)
verifyEqual(testCase, r.w, motorExact(p, r.t), AbsTol=5e-2)
end

% ---- 同じ計算なら、同じ答えになるか ----
function testFixedStepEqualsEuler(testCase)
p = motorParameters;
r = runMotorModel("test_brake", p, 10, Solver="ode1", FixedStep=0.01);
[t, w] = motorEuler(p, 10, 0.01);
verifyEqual(testCase, r.t, t, AbsTol=1e-9)
verifyEqual(testCase, r.w, w, AbsTol=1e-9)
verifyEqual(testCase, w(end), 99.9957, AbsTol=5e-5)   % 動画と同じ値
end

function testSmallerStepIsCloser(testCase)
p = motorParameters;
gap = zeros(1, 2);
steps = [0.02 0.01];
for k = 1:2
    [t, w] = motorEuler(p, 5, steps(k));
    gap(k) = max(abs(w - motorExact(p, t)));
end
verifyEqual(testCase, gap(1)/gap(2), 2, RelTol=0.02)  % 刻みを半分にすると、ずれも半分
end

function testExactFollowsTheEquation(testCase)
p = motorParameters(Torque=0.3, Inertia=0.02, Brake=0.05, InitialSpeed=20);
t = 0.4;
h = 1e-5;
slope = (motorExact(p, t+h) - motorExact(p, t-h))/(2*h);
verifyEqual(testCase, p.J*slope, p.T - p.b*motorExact(p, t), RelTol=1e-6)
end

function testWorkspaceIsNotChanged(testCase)
assignin("base", "J", 123)
cleaner = onCleanup(@() evalin("base", "clear J"));
r = runMotorModel("test_brake", motorParameters, 10);
verifyEqual(testCase, evalin("base", "J"), 123)
verifyEqual(testCase, r.w(end), 100, AbsTol=2e-2)
end

% ---- まちがった使い方 ----
function testZeroInertia(testCase)
verifyError(testCase, @() motorParameters(Inertia=0), "MATLAB:validators:mustBePositive")
end

function testStepDoesNotFit(testCase)
verifyError(testCase, @() motorEuler(motorParameters, 1, 0.3), "motorEuler:badStep")
end

function testNameInUse(testCase)
verifyError(testCase, @() buildMotorModel("peaks", Folder="."), "buildMotorModel:nameInUse")
end

function testUnsavedChangesAreKept(testCase)
buildMotorModel("test_edit", Folder=".");
cleaner = onCleanup(@() close_system("test_edit", 0));
set_param("test_edit/Brake", "Gain", "2*b")
verifyError(testCase, @() buildMotorModel("test_edit", Folder="."), "buildMotorModel:unsavedChanges")
verifyEqual(testCase, get_param("test_edit/Brake", "Gain"), '2*b')
end
