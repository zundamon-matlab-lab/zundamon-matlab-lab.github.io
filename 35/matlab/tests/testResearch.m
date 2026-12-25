function tests = testResearch
%TESTRESEARCH 関数とモデルが正しく動くかを確かめる自動テスト
%   このフォルダーの 1 つ上（main.m のある所）で runtests("tests") と打つ。
%   モデルは test_… という名前で組み立てて、保存しないで閉じるので、models の中の自分のモデルは変わらない。
%
% ずんだもんmatlab研究室 35本目「DCモーターの速度制御を要求仕様から論文の図まで」（説明用の例）
tests = functiontests(localfunctions);
end

function setupOnce(testCase)
import matlab.unittest.fixtures.PathFixture
import matlab.unittest.fixtures.WorkingFolderFixture
testCase.assumeNotEmpty(ver("simulink"), "Simulink が必要なテスト")
root = fileparts(fileparts(mfilename("fullpath")));
testCase.applyFixture(PathFixture(root));
testCase.applyFixture(PathFixture(fullfile(root, "models")));
testCase.applyFixture(WorkingFolderFixture);
testCase.TestData.root = root;
build_motor("test_motor_v1", false)
build_motor("test_motor_v2", true)
build_speed_pi("test_speed_pi")
testCase.addTeardown(@() close_system(["test_motor_v1" "test_motor_v2" "test_speed_pi"], 0))
% 動画で求めた数
testCase.TestData.v2 = struct("R", 2, "L", 1e-3, "K", 0.03, "J", 2.0078e-5, "b", 4.0319e-6, "Tf", 1.0015e-3);
testCase.TestData.cfg = struct("r_rad", 209.44, "t_ref", 0.1, "TL", 0.01, "t_load", 0.4, "Vmax", 12, ...
    "stopTime", 0.8, "maxStep", 1e-4, "relTol", 1e-4);
testCase.TestData.gains = @(lam) deal(2*2.0078e-5/0.03/lam, (2*4.0319e-6 + 0.03^2)/0.03/lam);
end

% ---- データと同定：動画の数が、もう一度出るか ----
function testIdentificationReproducesVideo(testCase)
here = cd(testCase.TestData.root);
goBack = onCleanup(@() cd(here));
[R, K, b1, J1] = identify;
verifyEqual(testCase, [R K], [2 0.03], RelTol=1e-3)
verifyEqual(testCase, b1, 7.4201e-6, RelTol=1e-3)
verifyEqual(testCase, J1, 2.0584e-5, RelTol=1e-3)
end

% ---- Simulink のモデル ----
function testMotorReachesSteadySpeed(testCase)
v1 = testCase.TestData.v2;
v1.Tf = 0;
t = (0:1e-3:0.6)';
w = run_motor("test_motor_v1", v1, t, 12*(t >= 0.05), testCase.TestData.cfg);
verifyEqual(testCase, w(end), 12*v1.K/(v1.R*v1.b + v1.K^2), RelTol=1e-4)
verifyEqual(testCase, max(abs(w(t < 0.05))), 0, AbsTol=1e-12)
end

function testMotorAgreesWithRk4(testCase)
p = testCase.TestData.v2;
t = (0:1e-3:0.6)';
V = 12*(t >= 0.05);
w = run_motor("test_motor_v2", p, t, V, testCase.TestData.cfg);
[tr, wr] = motor_rk4(p, t, V, 0.6);
verifyEqual(testCase, w, interp1(tr, wr, t), AbsTol=0.05)
end

function testMotorStopsAndStays(testCase)
% 電圧を 0 にすると、クーロン摩擦で止まって、そのまま動かない
p = testCase.TestData.v2;
t = (0:1e-3:1)';
w = run_motor("test_motor_v2", p, t, 3*(t < 0.3), testCase.TestData.cfg);
verifyEqual(testCase, w(t > 0.8), zeros(nnz(t > 0.8), 1), AbsTol=0.01)
end

function testChosenDesignMeetsSpec(testCase)
cfg = testCase.TestData.cfg;
[P, I] = testCase.TestData.gains(0.01);
m = evaluate(sim(speed_input(testCase.TestData.v2, P, I, cfg, "test_speed_pi")), cfg);
verifyEqual(testCase, m.rise, 0.0431, AbsTol=5e-4)      % 動画の数（RK4）と 0.5 ミリ秒以内
verifyEqual(testCase, m.os, 0, AbsTol=0.05)
verifyEqual(testCase, m.ts, 0.1125, AbsTol=1e-3)
verifyEqual(testCase, m.drop, 1.58, AbsTol=0.02)
verifyTrue(testCase, meets_spec(m, struct("rise", 0.05, "os", 5, "ts", 0.15, "drop", 3, "rec", 0.1)))
end

function testWindupWithoutClamping(testCase)
cfg = testCase.TestData.cfg;
[P, I] = testCase.TestData.gains(0.01);
in = setBlockParameter(speed_input(testCase.TestData.v2, P, I, cfg, "test_speed_pi"), ...
    "test_speed_pi/PID Controller", "AntiWindupMode", "none");
m = evaluate(sim(in), cfg);
verifyEqual(testCase, m.os, 7.32, AbsTol=0.03)
end

% ---- 評価の関数 ----
function testMetricsOfFirstOrder(testCase)
t = (0:1e-3:0.8)';
w = 209.44*(1 - exp(-(t - 0.1)/0.02)).*(t >= 0.1);
m = step_metrics(t, w, 209.44, 0.1, 0.45);
verifyEqual(testCase, m.rise, 0.02*log(9), AbsTol=5e-5)      % 1次遅れは 2.2 × 時定数
verifyEqual(testCase, m.ts, 0.02*log(50), AbsTol=5e-5)
end

function testMetricsNeverReached(testCase)
t = (0:0.01:0.8)';
m = step_metrics(t, 50*ones(size(t)), 209.44, 0.1, 0.4);
verifyTrue(testCase, isnan(m.rise) && isnan(m.ts))
verifyFalse(testCase, meets_spec(m, struct("rise", 0.05, "ts", 0.15)))
end

function testStopTimeTooShort(testCase)
t = (0:0.01:0.3)';
verifyError(testCase, @() step_metrics(t, t, 209.44, 0.1, 0.4), "step_metrics:noData")
end

% ---- 形のおかしいデータ ----
function testMissingColumn(testCase)
writetable(table((1:3)', (1:3)', VariableNames=["t" "speed"]), "bad1.csv")
verifyError(testCase, @() read_experiment("bad1.csv", ["t" "w"]), "read_experiment:missingColumn")
end

function testTimeNotIncreasing(testCase)
writetable(table([0; 2; 1], (1:3)', VariableNames=["t" "w"]), "bad2.csv")
verifyError(testCase, @() read_experiment("bad2.csv", ["t" "w"]), "read_experiment:badTime")
end

function testMissingValue(testCase)
writetable(table([0; 1; 2], [5; NaN; 7], VariableNames=["t" "w"]), "bad3.csv")
verifyError(testCase, @() read_experiment("bad3.csv", ["t" "w"]), "read_experiment:badValue")
end

function [R, K, b1, J1] = identify
% s1・s2 のスクリプトを、この関数の中だけで動かす（R・K・b1・J1 は s2 が作る）
[R, K, b1, J1] = deal(NaN);
cfg.L_catalog = 1e-3; %#ok<STRNU>
evalc("s1_data");
evalc("s2_identify");
end
