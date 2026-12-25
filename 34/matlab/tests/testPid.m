function tests = testPid
%TESTPID 関数とモデルが正しく動くかを確かめる自動テスト
%   このフォルダーの 1 つ上（main.m のある所）で runtests("tests") と打つ。
%
% ずんだもんmatlab研究室 34本目「PID制御でモーターの回転数を合わせる」（説明用の例）
tests = functiontests(localfunctions);
end

function setupOnce(testCase)
import matlab.unittest.fixtures.PathFixture
import matlab.unittest.fixtures.WorkingFolderFixture
testCase.applyFixture(PathFixture(fileparts(fileparts(mfilename("fullpath")))));
testCase.applyFixture(WorkingFolderFixture);
testCase.TestData.motor = struct("R", 1, "L", 0.05, "K", 0.1, "J", 0.01, "b", 0.01);
testCase.TestData.gains = struct("Kp", 10, "Ki", 50, "Kd", 0.2);
end

% ---- 動画の数（オイラー法・1 ms） ----
function testVideoProportionalOnly(testCase)
g = struct("Kp", 10, "Ki", 0, "Kd", 0);
d = simulatePid(testCase.TestData.motor, g, VoltageLimit=Inf, MotorStep="euler");
verifyEqual(testCase, d.w(end), 39.2, AbsTol=0.05)                 % 定常偏差が残る
end

function testVideoPeaks(testCase)
m = testCase.TestData.motor;
g = testCase.TestData.gains;
a = simulatePid(m, g, VoltageLimit=Inf, AntiWindup="none", MotorStep="euler");
b = simulatePid(m, g, AntiWindup="none", MotorStep="euler");
c = simulatePid(m, g, AntiWindup="conditional", MotorStep="euler");
verifyEqual(testCase, max(a.w), 47.3, AbsTol=0.05)
verifyEqual(testCase, max(b.w), 59.9, AbsTol=0.05)                 % ワインドアップ
verifyEqual(testCase, max(c.w), 40.2, AbsTol=0.05)
end

function testVideoLoadDip(testCase)
d = simulatePid(testCase.TestData.motor, testCase.TestData.gains, Load=[0 0; 2 0.2], StopTime=4, ...
    AntiWindup="conditional", MotorStep="euler");
verifyEqual(testCase, min(d.w(d.t >= 2)), 39.7, AbsTol=0.05)
verifyEqual(testCase, d.w(end), 40, AbsTol=0.01)
end

% ---- 答えがわかっている例 ----
function testOpenLoopMatchesSteadyState(testCase)
% ゲインを Kp だけにして落ち着かせた速さは、つり合いの式で書ける
m = testCase.TestData.motor;
d = simulatePid(m, struct("Kp", 1, "Ki", 0, "Kd", 0), VoltageLimit=Inf, StopTime=5);
gain = m.K/(m.R*m.b + m.K^2);
verifyEqual(testCase, d.w(end), 40*gain/(1 + gain), RelTol=1e-4)   % 33.3 rad/s
end

function testSmallerStepApproachesExact(testCase)
m = testCase.TestData.motor;
g = struct("Kp", 1, "Ki", 0, "Kd", 0);
fine  = simulatePid(m, g, SampleTime=1e-4, StopTime=0.5, MotorStep="euler");
exact = simulatePid(m, g, SampleTime=1e-4, StopTime=0.5);
verifyEqual(testCase, fine.w(end), exact.w(end), RelTol=1e-3)
end

function testMetricsOfFirstOrder(testCase)
t = (0:1e-4:1)';
m = stepMetrics(t, 40*(1 - exp(-t/0.05)), 40);
verifyEqual(testCase, m.rise, 0.05*log(9), AbsTol=2e-4)            % 1次遅れは 2.2 × 時定数
verifyEqual(testCase, m.settling, 0.05*log(50), AbsTol=2e-4)
verifyEqual(testCase, m.overshoot, 0)
end

function testMetricsNeverReached(testCase)
m = stepMetrics((0:9)', zeros(10, 1), 40);
verifyTrue(testCase, isnan(m.rise) && isnan(m.settling))
end

function testDerivativeOnMeasurementHasNoKick(testCase)
m = testCase.TestData.motor;
g = struct("Kp", 1, "Ki", 0, "Kd", 0.05);
a = simulatePid(m, g, Reference=[0 40; 1 60], VoltageLimit=Inf);
b = simulatePid(m, g, Reference=[0 40; 1 60], VoltageLimit=Inf, DerivativeOn="measurement");
k = find(a.t >= 1 - 1e-9, 1);
verifyGreaterThan(testCase, a.V(k), 900)                           % 目標を変えた瞬間に、はねる
verifyLessThan(testCase, b.V(k), 60)
end

function testTunedGainsMoveVoltageLess(testCase)
rng(0, "twister")
[~, s] = tunePid(testCase.TestData.motor, testCase.TestData.gains, InertiaScale=1, MaxEvaluations=60);
verifyLessThan(testCase, s.total(2), s.total(1))
verifyLessThan(testCase, s.voltageMotion(2), s.voltageMotion(1)/5)
end

% ---- Simulink のモデルと同じ答えになるか ----
function testAgainstSimulink(testCase)
testCase.assumeNotEmpty(ver("simulink"), "Simulink が必要なテスト")
buildPidModel("test_pid_model", Folder=".");
cleaner = onCleanup(@() close_system("test_pid_model", 0));
T = compareWithSimulink("test_pid_model", testCase.TestData.motor, testCase.TestData.gains, 1e-3, 24);
verifyLessThan(testCase, T.maxSpeedGap_rad_s(1), 1e-9)             % 同じ計算（オイラー法）
verifyLessThan(testCase, T.maxSpeedGap_rad_s(2:end), 1e-5)
end

% ---- まちがった入力 ----
function testMissingGain(testCase)
verifyError(testCase, @() simulatePid(testCase.TestData.motor, struct("Kp", 1)), "simulatePid:missingField")
end

function testStepsInWrongOrder(testCase)
verifyError(testCase, @() simulatePid(testCase.TestData.motor, testCase.TestData.gains, ...
    Reference=[1 40; 0 20]), "simulatePid:badSteps")
end
