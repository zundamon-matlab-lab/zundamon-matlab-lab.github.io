function tests = testHeat
%TESTHEAT 関数が正しく動くかを確かめる自動テスト
%   このフォルダーの 1 つ上（main.m のある所）で runtests("tests") と打つ。
%
% ずんだもんmatlab研究室 38本目「熱の伝わり方を差分法で」（説明用の例）
tests = functiontests(localfunctions);
end

function setupOnce(testCase)
root = fileparts(fileparts(mfilename("fullpath")));
testCase.applyFixture(matlab.unittest.fixtures.PathFixture(root));
hold100 = struct("type", "temperature", "value", 100);
hold20  = struct("type", "temperature", "value", 20);
testCase.TestData.p = struct("length", 0.1, "alpha", 1e-4, "initial", 20, "left", hold100, "right", hold20);
end

% ---- 動画の数 ----
function testVideoExplicit(testCase)
R = solveHeat(testCase.TestData.p, 60, Method="explicit");
verifyEqual(testCase, R.r, 0.4, AbsTol=1e-12)
verifyEqual(testCase, R.T(1:4, 2)', [100 52 20 20], AbsTol=1e-10)        % 最初の 0.1 秒の手計算
verifyEqual(testCase, R.T(11, [101 301 601]), [41.113 57.391 59.866], AbsTol=5e-4)
end

function testVideoImplicit(testCase)
p = testCase.TestData.p;
R = solveHeat(p, 10, TimeStep=1);
verifyEqual(testCase, R.T(11, end), 40.166, AbsTol=5e-4)
R = solveHeat(p, 10, TimeStep=10);
verifyEqual(testCase, R.T(11, end), 35.815, AbsTol=5e-4)
end

function testVideoInsulated(testCase)
p = testCase.TestData.p;
p.right = struct("type", "insulated");
R = solveHeat(p, 100, Method="explicit");
verifyEqual(testCase, R.T(end, [101 301 601]), [24.046 51.505 76.860], AbsTol=5e-4)
verifyEqual(testCase, R.t(find(R.T(end, :) >= 60, 1)), 37.9, AbsTol=1e-9)
end

% ---- 手で解いた式・pdepe とくらべる ----
function testMatchesExact(testCase)
p = testCase.TestData.p;
R = solveHeat(p, 10, Nodes=101, TimeStep=0.05, Method="crank-nicolson");
verifyEqual(testCase, R.T(:, end), exactHeat(p, R.x, 10), AbsTol=0.01)
p.right = struct("type", "insulated");
R = solveHeat(p, 60, Nodes=101, TimeStep=0.1, Method="crank-nicolson");
verifyEqual(testCase, R.T(:, end), exactHeat(p, R.x, 60), AbsTol=0.01)
end

function testMatchesPdepe(testCase)
p = testCase.TestData.p;
p.right = struct("type", "convection", "hOverK", 20, "ambient", 20);
R = solveHeat(p, 60, Nodes=101, TimeStep=0.1, Method="crank-nicolson");
T = solveHeatPdepe(p, linspace(0, 0.1, 201), [0 30 60]);
verifyEqual(testCase, R.T(1:10:end, end), T(1:20:end, 3), AbsTol=0.02)
end

function testSteadyConvection(testCase)
p = testCase.TestData.p;
p.right = struct("type", "convection", "hOverK", 20, "ambient", 20);
R = solveHeat(p, 5000, TimeStep=10);
verifyEqual(testCase, R.T(end, end), (100 + 20*0.1*20)/(1 + 20*0.1), AbsTol=1e-6)   % 46.67 ℃（手で解いた値）
end

% ---- 決まりごと ----
function testInsulatedBarKeepsHeat(testCase)
p = testCase.TestData.p;
p.left = struct("type", "insulated");
p.right = p.left;
p.initial = @(x) 20 + 80*(x < 0.05);
for method = ["explicit" "implicit" "crank-nicolson"]
    R = solveHeat(p, 50, Method=method);
    total = trapz(R.x, R.T);                                             % 棒の中の熱に比例する量
    verifyEqual(testCase, total, total(1)*ones(size(total)), RelTol=1e-10)
end
end

function testErrorOrder(testCase)
p = testCase.TestData.p;                                                 % なめらかな温度から始める
p.left.value = 0;
p.right.value = 0;
p.initial = @(x) sin(pi*x/0.1);
exact = exp(-1e-4*(pi/0.1)^2*10);
err = zeros(2, 2);
for k = 1:2
    dt = [2 1];
    A = solveHeat(p, 10, Nodes=401, TimeStep=dt(k));
    B = solveHeat(p, 10, Nodes=401, TimeStep=dt(k), Method="crank-nicolson", SoftStart=false);
    err(k, :) = abs([A.T(201, end) B.T(201, end)] - exact);
end
verifyEqual(testCase, err(1, :)./err(2, :), [2 4], AbsTol=0.15)          % 刻みを半分にすると、1/2 と 1/4
end

function testUnstableIsStopped(testCase)
p = testCase.TestData.p;
verifyError(testCase, @() solveHeat(p, 3, TimeStep=0.15, Method="explicit"), "solveHeat:unstable")
R = solveHeat(p, 30, TimeStep=0.125, Method="explicit");                 % r = 0.5 ちょうどは大丈夫
verifyEqual(testCase, max(R.T, [], "all"), 100, AbsTol=1e-9)
end

function testOvershootIsReported(testCase)
p = testCase.TestData.p;
f = @() solveHeat(p, 10, TimeStep=5, Method="crank-nicolson", SoftStart=false);
R = verifyWarning(testCase, f, "solveHeat:overshoot");
verifyEqual(testCase, R.overshoot, 36.8, AbsTol=0.1)                     % 136.8 ℃になってしまう
R = solveHeat(p, 10, TimeStep=5, Method="crank-nicolson");
verifyLessThan(testCase, R.overshoot, 1e-6)
end

function testBadInputs(testCase)
p = testCase.TestData.p;
verifyError(testCase, @() solveHeat(p, 1, TimeStep=0.3), "solveHeat:timeStep")
p.right = struct("type", "leak");
verifyError(testCase, @() solveHeat(p, 1), "solveHeat:badEnd")
verifyError(testCase, @() exactHeat(p, 0.05, 1), "exactHeat:notSupported")
end
