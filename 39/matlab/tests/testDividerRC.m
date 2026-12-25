function tests = testDividerRC
%TESTDIVIDERRC 関数が正しく動くかを確かめる自動テスト
%   このフォルダーの 1 つ上（main.m のある所）で runtests("tests") と打つ。
%
% ずんだもんmatlab研究室 39本目「分圧とRC回路」（説明用の例）
tests = functiontests(localfunctions);
end

function setupOnce(testCase)
root = fileparts(fileparts(mfilename("fullpath")));
testCase.applyFixture(matlab.unittest.fixtures.PathFixture(root));
testCase.TestData.root = root;
testCase.TestData.spec = struct("vin", 5, "vinMax", 5.5, "limit", 3.3, "loadR", 1e6, ...
    "tolerance", 0.05, "maxCurrent", 1e-3, "maxDrop", 0.01);
end

% ---- 分圧 ----
function testVideoDivider(testCase)
s = testCase.TestData.spec;
s.loadR = Inf;
T = evaluateDivider(12e3, 20e3, s);
verifyEqual(testCase, T.vout_V, 3.125, AbsTol=1e-12)
verifyEqual(testCase, T.highest_V, 3.5648, AbsTol=5e-5)      % 5.5 V で、ばらつきが悪い向きに重なったとき
verifyFalse(testCase, T.ok)
s.vinMax = 5;
T = evaluateDivider(12e3, 20e3, s);
verifyEqual(testCase, [T.lowest_V T.highest_V], [3.0063 3.2407], AbsTol=5e-5)
end

function testLoadResistance(testCase)
s = testCase.TestData.spec;
load_ = [1e3 1e4 1e5 1e6];
v = zeros(1, 4);
for k = 1:4
    s.loadR = load_(k);
    v(k) = evaluateDivider(12e3, 20e3, s).vout_V;
end
verifyEqual(testCase, v, [0.3676 1.7857 2.9070 3.1017], AbsTol=5e-5)
end

function testSeries(testCase)
verifyEqual(testCase, eSeries("E12", 1, 9)', [1 1.2 1.5 1.8 2.2 2.7 3.3 3.9 4.7 5.6 6.8 8.2], AbsTol=1e-12)
verifyEqual(testCase, numel(eSeries("E24", 1e3, 9.99e5)), 72)
e96 = eSeries("E96", 100, 999);
verifyEqual(testCase, numel(e96), 96)
verifyEqual(testCase, e96([1 2 48 96])', [100 102 309 976], AbsTol=1e-9)
end

function testChoicesSatisfyAll(testCase)
s = testCase.TestData.spec;
T = chooseDivider(s, Count=1000);
verifyGreaterThan(testCase, height(T), 100)
verifyTrue(testCase, all(T.ok))
rng(39, "twister")                                           % ばらつきを乱数で入れても、上限をこえない
n = height(T);
r1 = T.R1.*(0.95 + 0.1*rand(n, 200));
r2 = T.R2.*(0.95 + 0.1*rand(n, 200));
verifyLessThanOrEqual(testCase, max(5.5*r2./(r1 + r2), [], "all"), 3.3)
s.maxCurrent = 1e-7;
verifyError(testCase, @() chooseDivider(s), "chooseDivider:noChoice")
end

% ---- RC 回路 ----
function testStepMatchesVideo(testCase)
v = rcResponse([0 0.1 0.3 0.5], [5 5 5 5], 10e3, 10e-6);
verifyEqual(testCase, v', [0 3.1606 4.7511 4.9663], AbsTol=5e-5)
end

function testSquareWaveSettles(testCase)
% 方形波のくり返しが落ち着くと、最大は 5/(1 + exp(-半周期/時定数))、最小は 5 からそれを引いた値になる
tau = 0.1;
for T = [1 0.2 0.02]
    n = 200*(ceil(15*tau/T) + 1);
    v = rcResponse((0:n)'*T/200, 5*(mod((0:n)', 200) < 100), 10e3, 10e-6, Hold="previous");
    top = 5/(1 + exp(-T/2/tau));
    verifyEqual(testCase, [min(v(end-200:end)) max(v(end-200:end))], [5-top top], AbsTol=2e-6)
end
end

function testSineMatchesFormula(testCase)
w = 2*pi*1.5915;                                             % 折れ点周波数のあたり
t = (0:0.001:5)';
v = rcResponse(t, sin(w*t), 10e3, 10e-6);
g = 1/(1 + 1i*w*0.1);                                        % 正弦波が何倍になって、どれだけ遅れるか
late = t > 3;
verifyEqual(testCase, v(late), abs(g)*sin(w*t(late) + angle(g)), AbsTol=1e-4)
end

function testMatchesOde45(testCase)
u = @(t) 2 + sin(7*t) + 0.5*cos(20*t);
tau = 0.1/(1 + 10e3/50e3);                                   % 50 kΩ の装置をつないだとき
options = odeset(RelTol=1e-9, AbsTol=1e-11);
t = (0:0.0005:1)';
[~, expected] = ode45(@(t, v) (u(t)/(1 + 10e3/50e3) - v)/tau, t, 0.7, options);
v = rcResponse(t, u(t), 10e3, 10e-6, V0=0.7, LoadR=50e3);
verifyEqual(testCase, v, expected, AbsTol=2e-5)
end

function testCoarseGridStaysExact(testCase)
fine = rcResponse((0:0.001:1)', ones(1001, 1), 10e3, 10e-6);
coarse = rcResponse((0:0.25:1)', ones(5, 1), 10e3, 10e-6);   % 時定数より粗くても同じ答え
verifyEqual(testCase, coarse, fine(1:250:end), AbsTol=1e-12)
verifyError(testCase, @() rcResponse([0 0], [1 1], 1, 1), "rcResponse:badInput")
end

% ---- 時定数の当てはめ ----
function testFitExactData(testCase)
t = (0:0.02:0.6)';
r = fitTimeConstant(t, 1.2 + 3.4*exp(-t/0.137));
verifyEqual(testCase, [r.tau r.start r.final], [0.137 4.6 1.2], RelTol=1e-6)
end

function testFitVideoData(testCase)
D = readmatrix(fullfile(testCase.TestData.root, "data", "rc_meas.csv"));
r = fitTimeConstant(D(:, 1), D(:, 2));
verifyEqual(testCase, [r.tau r.final], [0.09945445 4.99164996], RelTol=1e-5)       % SciPy の curve_fit の値
verifyEqual(testCase, r.tauError, 0.00048067, RelTol=1e-3)
verifyEqual(testCase, r.tauInterval, [0.09849751 0.10041138], RelTol=1e-5)
end

function testIntervalCoversTruth(testCase)
rng(390, "twister")
t = (0:0.02:0.5)';
hit = false(400, 1);
for k = 1:numel(hit)
    r = fitTimeConstant(t, 5*(1 - exp(-t/0.1)) + 0.05*randn(size(t)));
    hit(k) = r.tauInterval(1) <= 0.1 && 0.1 <= r.tauInterval(2);
end
verifyEqual(testCase, mean(hit), 0.95, AbsTol=0.04)          % 95% 区間に、本当の値が約 95% 入る
end

function testFitRefusesStraightLine(testCase)
t = (0:0.01:0.1)';
verifyError(testCase, @() fitTimeConstant(t, 3*t), "fitTimeConstant:notExponential")
verifyError(testCase, @() fitTimeConstant(t, ones(3, 1)), "fitTimeConstant:badData")
end
