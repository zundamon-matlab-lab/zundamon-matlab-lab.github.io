function tests = testSpring
%TESTSPRING 関数が正しく動くかを確かめる自動テスト
%   このフォルダーの 1 つ上（main.m のある所）で runtests("tests") と打つ。
%
% ずんだもんmatlab研究室 25本目「ばねの振動を ode45 で解く」（説明用の例）
tests = functiontests(localfunctions);
end

function setupOnce(testCase)
root = fileparts(fileparts(mfilename("fullpath")));
testCase.applyFixture(matlab.unittest.fixtures.PathFixture(root));
testCase.TestData.root = root;
testCase.TestData.p = struct("m", 1, "k", 100, "c", 2);          % 動画の値
end

% ---- 揺れの特ちょう ----
function testConstants(testCase)
q = springConstants(testCase.TestData.p);
verifyEqual(testCase, [q.omega0 q.cCritical q.zeta], [10 20 0.1], AbsTol=1e-12)
verifyEqual(testCase, q.omegaD, 10*sqrt(0.99), AbsTol=1e-12)
q = springConstants(struct("m", 1, "k", 100, "c", 60));          % 揺れない場合
verifyTrue(testCase, isnan(q.omegaD) && isnan(q.omegaPeak))
verifyError(testCase, @() springConstants(struct("m", 0, "k", 1, "c", 1)), "springConstants:badParameter")
end

% ---- 手で解いた式とくらべる ----
function testNoDamping(testCase)
t = (0:0.01:5)';
S = simulateSpring(struct("m", 1, "k", 100, "c", 0), t, 0.1, 0);
verifyEqual(testCase, S.position, 0.1*cos(10*t), AbsTol=1e-6)
verifyEqual(testCase, S.velocity, -sin(10*t), AbsTol=1e-5)
end

function testWithDamping(testCase)
t = (0:0.01:5)';
S = simulateSpring(testCase.TestData.p, t, 0.1, 0);
wd = sqrt(99);                                                   % 減る速さは 1 [1/s]
verifyEqual(testCase, S.position, 0.1*exp(-t).*(cos(wd*t) + sin(wd*t)/wd), AbsTol=1e-6)
end

function testCriticalDamping(testCase)
t = (0:0.01:2)';
S = simulateSpring(struct("m", 1, "k", 100, "c", 20), t, 0.1, 0);
verifyEqual(testCase, S.position, 0.1*(1 + 10*t).*exp(-10*t), AbsTol=1e-6)
last = find(abs(S.position) >= 1e-3, 1, "last");
verifyEqual(testCase, t(last + 1), 0.67, AbsTol=1e-9)            % 動画の「1 mm より小さくなる時刻」
end

% ---- 外から揺らす ----
function testResonance(testCase)
R = harmonicResponse(testCase.TestData.p, 1, [2 10 20]);
verifyEqual(testCase, R.amplitude, R.amplitudeExact, AbsTol=1e-7)
verifyEqual(testCase, R.amplitude(2), 0.05, AbsTol=1e-6)         % F0/(c*w) = 1/(2*10)
verifyEqual(testCase, R.lag, R.lagExact, AbsTol=1e-2)
verifyEqual(testCase, R.lag(2), 90, AbsTol=1e-2)                 % 固有の速さでは、ちょうど 4 分の 1 周おくれる
end

function testResonanceNeedsDamping(testCase)
verifyError(testCase, @() harmonicResponse(struct("m", 1, "k", 100, "c", 0), 1, 10), "harmonicResponse:noDamping")
end

% ---- データから減衰比を求める ----
function testDampingFromCleanData(testCase)
t = (0:0.005:3)';
S = simulateSpring(testCase.TestData.p, t, 0.1, 0);
r = estimateDamping(t, S.position + 0.02);                       % 中心が 2 cm ずれている
verifyEqual(testCase, r.zeta, 0.1, AbsTol=1e-3)
verifyEqual(testCase, r.omega0, 10, AbsTol=2e-2)
verifyEqual(testCase, r.model(t), S.position + 0.02, AbsTol=1e-3)
end

function testDampingFromMeasuredFile(testCase)
D = readtable(fullfile(testCase.TestData.root, "data", "free_decay.csv"));
r = estimateDamping(D.time_s, D.position_mm);                    % 本当の値は 0.1 と 10
verifyEqual(testCase, r.zeta, 0.1, AbsTol=5e-3)
verifyEqual(testCase, r.omega0, 10, AbsTol=0.05)
end

function testBadData(testCase)
t = (0:0.01:3)';
verifyError(testCase, @() estimateDamping(t, exp(-t)), "estimateDamping:tooFewPeaks")
verifyError(testCase, @() estimateDamping(flip(t), cos(t)), "estimateDamping:badData")
verifyError(testCase, @() estimateDamping(t, exp(0.5*t).*cos(20*t)), "estimateDamping:notDecaying")
verifyError(testCase, @() simulateSpring(testCase.TestData.p, [0 5], 0.1, 0), "simulateSpring:badTime")
end

% ---- 動く絵 ----
function testAnimationFile(testCase)
f = testCase.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture);
file = fullfile(f.Folder, "spring.gif");
saveSpringAnimation(file, simulateSpring(testCase.TestData.p, 0:0.01:0.5, 0.1, 0), FramesPerSecond=10)
verifyEqual(testCase, numel(imfinfo(file)), 6)                   % 0〜0.5 秒を 0.1 秒ごと
end
