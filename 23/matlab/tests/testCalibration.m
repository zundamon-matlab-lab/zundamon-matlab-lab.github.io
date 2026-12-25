function tests = testCalibration
%TESTCALIBRATION 関数が正しく動くかを確かめる自動テスト
%   このフォルダーの 1 つ上（main.m のある所）で runtests("tests") と打つ。
%
% ずんだもんmatlab研究室 23本目「表の間の値を補間で求める」（説明用の例）
tests = functiontests(localfunctions);
end

function setupOnce(testCase)
root = fileparts(fileparts(mfilename("fullpath")));
testCase.applyFixture(matlab.unittest.fixtures.PathFixture(root));
K = readtable(fullfile(root, "data", "calibration.csv"));
testCase.TestData.V = K.voltage;
testCase.TestData.T = K.temperature;
testCase.TestData.measured = [0.45 1.20 2.00 2.95 3.90];
end

% ---- 動画の数 ----
function testVideoReadings(testCase)
D = testCase.TestData;
cal = Calibration(D.V, D.T);
verifyEqual(testCase, cal.read(D.measured), [11.25 29.64 48.60 70.34 91.30], AbsTol=0.005)
verifyEqual(testCase, cal.read(2.00), 48.6047, AbsTol=5e-5)
end

function testVideoForward(testCase)
D = testCase.TestData;
cal = Calibration(D.V, D.T);
verifyEqual(testCase, cal.signalFor([25 50 75]), [1.0075 2.0600 3.1575], AbsTol=1e-12)
end

% ---- 別の計算（Python の SciPy）で求めた値と比べる ----
function testPchipAndSpline(testCase)
D = testCase.TestData;
p = Calibration(D.V, D.T, Method="pchip").read(D.measured);
s = Calibration(D.V, D.T, Method="spline").read(D.measured);
verifyEqual(testCase, p, [11.3388472983 29.7289352649 48.6904922496 70.4212366166 91.3875618179], AbsTol=1e-9)
verifyEqual(testCase, s, [11.3417189165 29.7290112308 48.6903415158 70.4213234283 91.3839819779], AbsTol=1e-9)
end

function testCompareMethods(testCase)
D = testCase.TestData;
C = compareMethods(D.V, D.T);
verifyEqual(testCase, C.maxError, [0.368098159509; 0.058650836751; 0.002362124291], AbsTol=1e-9)
verifyEqual(testCase, C.rmsError, [0.349635538035; 0.047869372454; 0.001863182860], AbsTol=1e-9)
end

% ---- 決まりごと ----
function testRoundTrip(testCase)
D = testCase.TestData;
for method = ["linear" "pchip" "spline"]
    cal = Calibration(D.V, D.T, Method=method);
    verifyEqual(testCase, cal.read(cal.signalFor([0 3 33 71 100])), [0 3 33 71 100], AbsTol=1e-9)
end
end

function testUncertainty(testCase)
% 0〜0.80 mV の区間の傾きは 20/0.80 = 25 ℃/mV
D = testCase.TestData;
cal = Calibration(D.V, D.T, SignalStd=0.005, ValueStd=0.1);
[~, u] = cal.read(0.45);
verifyEqual(testCase, u, sqrt((25*0.005)^2 + 0.1^2), RelTol=1e-6)
end

function testDecreasingSensor(testCase)
% 温度が上がると値が下がるセンサーでも使える。並び順はばらばらでよい
cal = Calibration([10 2 5], [0 80 40]);
verifyEqual(testCase, cal.read([2 3.5 5 7.5 10]), [80 60 40 20 0], AbsTol=1e-12)
verifyEqual(testCase, cal.signalFor(60), 3.5, AbsTol=1e-12)
end

function testOutside(testCase)
D = testCase.TestData;
cal = Calibration(D.V, D.T);
v = verifyWarning(testCase, @() cal.read([2.00 4.50]), "Calibration:outside");
verifyEqual(testCase, isnan(v), [false true])
[~, u, inside] = cal.read([2.00 4.50 NaN]);
verifyEqual(testCase, inside, [true false false])
verifyEqual(testCase, isnan(u), [false true true])
end

% ---- 使えない表 ----
function testBadTables(testCase)
verifyError(testCase, @() Calibration([1 2 2 3], [1 2 3 4]), "Calibration:duplicate")
verifyError(testCase, @() Calibration([1 2 3 4], [1 3 2 4]), "Calibration:notMonotonic")
verifyError(testCase, @() Calibration([1 2 3], [1 2]), "Calibration:size")
end

function testSplineOvershoot(testCase)
% 急に変わる表：spline は行き過ぎるので断り、pchip は使える（動画の 0 0 0 1 1 1 に近い例）
x = 1:6;
y = [0 0.01 0.02 1 1.01 1.02];
verifyError(testCase, @() Calibration(x, y, Method="spline"), "Calibration:overshoot")
v = Calibration(x, y, Method="pchip").read(1:0.01:6);
verifyGreaterThan(testCase, diff(v), 0)
end
