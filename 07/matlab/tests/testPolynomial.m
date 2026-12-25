function tests = testPolynomial
%TESTPOLYNOMIAL 関数が正しく動くかを確かめる自動テスト
%   このフォルダーの 1 つ上（main.m のある所）で runtests("tests") と打つ。
%
% ずんだもんmatlab研究室 7本目「近似直線と近似曲線」（説明用の例）
tests = functiontests(localfunctions);
end

function setupOnce(testCase)
root = fileparts(fileparts(mfilename("fullpath")));
testCase.applyFixture(matlab.unittest.fixtures.PathFixture(root));
S = readtable(fullfile(root, "spring.csv"));
C = readtable(fullfile(root, "coffee.csv"));
testCase.TestData.weight = S.weight;
testCase.TestData.len = S.len;
testCase.TestData.time = C.time;
testCase.TestData.temp = C.temp;
end

% ---- 動画の数 ----
function testVideoSpring(testCase)
D = testCase.TestData;
fit = fitPolynomial(D.weight, D.len, 1);
verifyEqual(testCase, fit.p, [0.0197 10.0429], AbsTol=5e-5)
verifyEqual(testCase, fit.r2, 0.9980, AbsTol=5e-5)
verifyEqual(testCase, predictPolynomial(fit, 120).y, 12.4086, AbsTol=5e-5)
end

function testVideoCoffee(testCase)
D = testCase.TestData;
C = compareDegrees(D.time, D.temp, 2, At=60);
verifyEqual(testCase, C.r2, [0.9368; 0.9980], AbsTol=5e-5)
verifyEqual(testCase, C.yAt, [-21.8571; 77.1429], AbsTol=5e-5)
end

% ---- 信頼区間（別の計算（Python の SciPy）で求めた値と比べる） ----
function testConfidenceIntervals(testCase)
D = testCase.TestData;
fit = fitPolynomial(D.weight, D.len, 1);
verifyEqual(testCase, fit.coefficients.se, [0.00039383; 0.07099871], RelTol=1e-5)
verifyEqual(testCase, fit.coefficients.low,  [0.018701913561610; 9.860349157540941], RelTol=1e-9)
verifyEqual(testCase, fit.coefficients.high, [0.020726657866961; 10.225365128173340], RelTol=1e-9)
P = predictPolynomial(fit, 120);
verifyEqual(testCase, [P.lineLow P.lineHigh], [12.302876672821230 12.514266184321622], RelTol=1e-9)
verifyEqual(testCase, [P.newLow P.newHigh],   [12.120623173360501 12.696519683782350], RelTol=1e-9)
end

function testTValue(testCase)
% 教科書の t 分布の表：自由度 5 で 2.571、自由度 10 の 99% で 3.169
x = (1:7)';
verifyEqual(testCase, fitPolynomial(x, sin(x), 1).t, 2.5705818, AbsTol=1e-6)
x = (1:12)';
verifyEqual(testCase, fitPolynomial(x, sin(x), 1, Confidence=0.99).t, 3.1692727, AbsTol=1e-6)
end

% ---- 答えがわかっている例 ----
function testExactQuadratic(testCase)
x = linspace(-2, 3, 9)';
fit = fitPolynomial(x, 2*x.^2 - 3*x + 1, 2);
verifyEqual(testCase, fit.p, [2 -3 1], AbsTol=1e-10)
verifyEqual(testCase, fit.r2, 1, AbsTol=1e-12)
verifyEqual(testCase, string(fit.coefficients.Properties.RowNames)', ["x^2" "x" "constant"])
end

function testLeaveOneOutBySlowWay(testCase)
% 式で求めた looRmse が、本当に 1 点ずつ外して計算した値と同じか
D = testCase.TestData;
C = compareDegrees(D.time, D.temp, 4);
n = numel(D.time);
for degree = 1:4
    miss = zeros(n, 1);
    for k = 1:n
        keep = (1:n)' ~= k;
        [p, ~, mu] = polyfit(D.time(keep), D.temp(keep), degree);
        miss(k) = D.temp(k) - polyval(p, D.time(k), [], mu);
    end
    verifyEqual(testCase, C.looRmse(degree), sqrt(mean(miss.^2)), RelTol=1e-8)
end
end

function testDegreeChoice(testCase)
% 決定係数は次数とともに上がるが、1 点ずつ外すと 4 次は悪くなる
D = testCase.TestData;
C = compareDegrees(D.time, D.temp, 4);
verifyGreaterThan(testCase, diff(C.r2), 0)
[~, best] = min(C.looRmse);
verifyEqual(testCase, best, 3)
[~, best] = min(compareDegrees(D.weight, D.len, 4).looRmse);
verifyEqual(testCase, best, 1)
end

% ---- 範囲の外と、まちがった入力 ----
function testOutsideWarning(testCase)
D = testCase.TestData;
fit = fitPolynomial(D.weight, D.len, 1);
P = verifyWarning(testCase, @() predictPolynomial(fit, [120 1000]), "predictPolynomial:outside");
verifyEqual(testCase, P.outside, [false; true])
verifyEqual(testCase, P.y(2), 29.7571, AbsTol=5e-5)
verifyGreaterThan(testCase, P.lineHigh(2) - P.lineLow(2), P.lineHigh(1) - P.lineLow(1))
end

function testTooFewPoints(testCase)
verifyError(testCase, @() fitPolynomial([1 2 3], [1 2 3], 2), "fitPolynomial:tooFewPoints")
verifyError(testCase, @() fitPolynomial([1 1 1 1], [1 2 3 4], 1), "fitPolynomial:tooFewPoints")
verifyError(testCase, @() compareDegrees(1:4, 1:4, 3), "compareDegrees:tooFewPoints")
end

function testSizeMismatch(testCase)
verifyError(testCase, @() fitPolynomial(1:5, 1:4, 1), "fitPolynomial:sizeMismatch")
end

function testMissingValue(testCase)
verifyError(testCase, @() fitPolynomial(1:5, [1 2 NaN 4 5], 1), "MATLAB:validators:mustBeFinite")
end
