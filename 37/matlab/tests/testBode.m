function tests = testBode
%TESTBODE 関数が正しく動くかを確かめる自動テスト
%   このフォルダーの 1 つ上（main.m のある所）で runtests("tests") と打つ。
%   関数を書きかえたら、もう一度動かして、全部「成功」になるか見る。
%
% ずんだもんmatlab研究室 37本目「伝達関数とボード線図」（説明用の例）
tests = functiontests(localfunctions);
end

function setupOnce(testCase)
root = fileparts(fileparts(mfilename("fullpath")));
testCase.applyFixture(matlab.unittest.fixtures.PathFixture(root));
testCase.TestData.root = root;
testCase.TestData.den = conv([0.05 1], [0.01 0.01]) + [0 0 0.01];     % 動画のモーター（分子は 0.1）
testCase.TestData.loopDen = @(den) conv(den, [0.01 1]);               % センサーの遅れを足す
end

% ---- 動画の数（余裕の数は、GNU Octave の control パッケージの margin とも同じ） ----
function testFirstOrderResponse(testCase)
H = freqResponse(5, [0.5 1], [0 0.5 2 20]);
verifyEqual(testCase, abs(H), [5 4.8507 3.5355 0.4975], AbsTol=1e-4)
verifyEqual(testCase, rad2deg(angle(H)), [0 -14.036 -45 -84.289], AbsTol=1e-3)
end

function testProportionalMargins(testCase)
den = testCase.TestData.den;
M = stabilityMargins(0.1, den);
verifyEqual(testCase, [M.gainMargin M.phaseMargin M.wPhase], [Inf 76.726 9.2694], AbsTol=1e-3)
M = stabilityMargins(0.1, testCase.TestData.loopDen(den));
verifyEqual(testCase, [M.gainMargin M.phaseMargin], [12.747 71.580], AbsTol=1e-3)
verifyEqual(testCase, [M.wGain M.wPhase], [46.260 9.2350], AbsTol=1e-3)
end

function testPiMarginsAndStep(testCase)
%      Kp  Ki ゲイン余裕 位相余裕  行き過ぎ 落ち着く時刻
V = [   1   1   12.027   65.229     0.12     1.84
        1   2   11.308   58.813     8.97     0.41
        1   4    9.8769  46.842    24.8      0.51];
for k = 1:3
    num = 0.1*V(k, 1:2);
    den = testCase.TestData.loopDen(conv([1 0], testCase.TestData.den));
    M = stabilityMargins(num, den);
    verifyEqual(testCase, [M.gainMargin M.phaseMargin], V(k, 3:4), AbsTol=1e-3)
    verifyTrue(testCase, M.stable)
    [~, m] = stepResponse(conv(num, [0.01 1]), den + [0 0 0 num], 0:0.0005:5);
    verifyEqual(testCase, [m.overshoot m.settling], V(k, 5:6), AbsTol=0.05)
end
end

function testUnstableGains(testCase)
num = 0.1*[10 50];                                       % 34本目のゲインに、センサーの遅れを入れる
den = testCase.TestData.loopDen(conv([1 0], testCase.TestData.den));
M = stabilityMargins(num, den);
verifyEqual(testCase, [M.gainMargin M.phaseMargin], [0.9165 -1.6754], AbsTol=1e-3)
verifyFalse(testCase, M.stable)
verifyEqual(testCase, max(real(M.poles)), 0.5439, AbsTol=1e-3)
[~, m] = stepResponse(conv(num, [0.01 1]), den + [0 0 0 num], 0:0.001:1);
verifyTrue(testCase, isnan(m.overshoot))
end

function testVideoMeasurement(testCase)
file = fullfile(testCase.TestData.root, "data", "meas_05.csv");
T = measureResponse(file, 10, 5);
verifyEqual(testCase, T.gain, 0.91593, AbsTol=1e-5)
verifyEqual(testCase, T.phase, -105.96, AbsTol=5e-3)
end

% ---- 答えがわかっている例 ----
function testGainMarginIsTheBoundary(testCase)
den = testCase.TestData.loopDen(testCase.TestData.den);
M = stabilityMargins(0.1, den);
edge = stabilityMargins(0.1*M.gainMargin, den);           % 余裕と同じ倍にすると、ちょうど境目
verifyEqual(testCase, max(real(edge.poles)), 0, AbsTol=1e-8)
end

function testStepMatchesFormula(testCase)
t = (0:0.1:3)';                                          % 粗い刻みでも、式とぴったり合う
[y, m] = stepResponse(5, [0.5 1], t);
verifyEqual(testCase, y, 5*(1 - exp(-t/0.5)), AbsTol=1e-12)
verifyEqual(testCase, [m.final m.overshoot], [5 0], AbsTol=1e-9)
end

function testFitSineAndItsError(testCase)
rng(37, "twister")
t = (0:0.01:7)';                                         % 周期の整数倍ではない長さ
a = zeros(300, 1);
p = zeros(300, 1);
for k = 1:300
    S = fitSine(t, 2 + 0.8*sin(3*t + 0.5) + 0.2*randn(size(t)), 3);
    a(k) = S.amplitude;
    p(k) = S.phase;
end
verifyEqual(testCase, [mean(a) mean(p)], [0.8 rad2deg(0.5)], RelTol=5e-3)
verifyEqual(testCase, [std(a) std(p)], [S.amplitudeError S.phaseError], RelTol=0.15)
end

% ---- まちがった入力 ----
function testBadInput(testCase)
verifyError(testCase, @() stabilityMargins([1 2 3], [1 1]), "stabilityMargins:improper")
verifyError(testCase, @() stepResponse(1, [1 1], [0 1 3]), "stepResponse:timeGrid")
verifyError(testCase, @() fitSine(0:9, 0:9, 0.1), "fitSine:recordTooShort")
file = fullfile(testCase.TestData.root, "data", "meas_05.csv");
verifyError(testCase, @() measureResponse(file, [1 2], 5), "measureResponse:sizeMismatch")
end
