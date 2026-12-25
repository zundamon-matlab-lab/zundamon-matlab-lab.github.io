function tests = testUncertainty
%TESTUNCERTAINTY 関数が正しく動くかを確かめる自動テスト
%   このフォルダーの 1 つ上（main.m のある所）で runtests("tests") と打つ。
%
% ずんだもんmatlab研究室 28本目「誤差の伝わり方を調べる」（説明用の例）
tests = functiontests(localfunctions);
end

function setupOnce(testCase)
root = fileparts(fileparts(mfilename("fullpath")));
testCase.applyFixture(matlab.unittest.fixtures.PathFixture(root));
end

% ---- 動画の数（手で計算できる式と同じになるか） ----
function testResistance(testCase)
r = propagateUncertainty(@(V, I) V./I, [5 0.1], [0.02 0.001]);
verifyEqual(testCase, r.value, 50, AbsTol=1e-12)
verifyEqual(testCase, r.std, 50*sqrt((0.02/5)^2 + (0.001/0.1)^2), RelTol=1e-6)
verifyEqual(testCase, r.mcStd, 0.5385, RelTol=0.01)
verifyTrue(testCase, r.linearOk)
end

function testSumAndDifference(testCase)
a = propagateUncertainty(@(x, y) x + y, [10 20], [0.3 0.4]);
b = propagateUncertainty(@(x, y) y - x, [10 20], [0.3 0.4]);
verifyEqual(testCase, [a.std b.std], [0.5 0.5], RelTol=1e-9)
verifyEqual(testCase, [a.mcStd b.mcStd], [0.5 0.5], RelTol=0.01)
end

function testBudget(testCase)
B = propagateUncertainty(@(V, I) V./I, [5 0.1], [0.02 0.001], Names=["V" "I"]).budget;
verifyEqual(testCase, B.effect, [0.2; 0.5], RelTol=1e-6)
verifyEqual(testCase, sum(B.share), 100, RelTol=1e-9)
verifyEqual(testCase, B.stdIfHalved, 50*[hypot(0.002, 0.01); hypot(0.004, 0.005)], RelTol=1e-6)
end

function testSquareIsNotIndependent(testCase)
% 同じ値の 2 乗は、相関 1 の 2 つの値のかけ算と同じ。別々に測った値のかけ算とはちがう
p = propagateUncertainty(@(V) V.^2/50, 5, 0.02);
same = propagateUncertainty(@(a, b) a.*b/50, [5 5], [0.02 0.02], Correlation=ones(2));
apart = propagateUncertainty(@(a, b) a.*b/50, [5 5], [0.02 0.02]);
verifyEqual(testCase, p.std, 0.004, RelTol=1e-6)
verifyEqual(testCase, same.std, p.std, RelTol=1e-6)
verifyEqual(testCase, same.mcStd, 0.004, RelTol=0.01)
verifyEqual(testCase, apart.std, 0.004/sqrt(2), RelTol=1e-6)
end

function testLargeSpread(testCase)
% 電流のばらつきが 10% のとき。くらべる数は、別の計算（Python、400 万回）で求めた
r = propagateUncertainty(@(V, I) V./I, [5 0.1], [0.02 0.01]);
verifyFalse(testCase, r.linearOk)
verifyEqual(testCase, r.std, 5.0040, AbsTol=5e-5)
verifyEqual(testCase, [r.mcMean r.mcStd], [50.517 5.218], RelTol=0.015)
verifyEqual(testCase, [r.mcLow r.mcHigh], [41.80 62.20], RelTol=0.01)
end

% ---- 相関とばらつきの形 ----
function testNegativeCorrelationCancels(testCase)
r = propagateUncertainty(@(a, b) a + b, [1 2], [0.1 0.1], Correlation=[1 -1; -1 1]);
verifyEqual(testCase, r.std, 0, AbsTol=1e-9)
verifyEqual(testCase, r.mcStd, 0, AbsTol=1e-9)
end

function testUniform(testCase)
% ±1 の中で一様なら、標準偏差は 1/√3。真ん中の 95% は ±0.95
r = propagateUncertainty(@(x) x, 0, 1/sqrt(3), Distribution="uniform");
verifyEqual(testCase, r.mcStd, 1/sqrt(3), RelTol=0.01)
verifyEqual(testCase, [r.mcLow r.mcHigh], [-0.95 0.95], AbsTol=0.01)
verifyLessThanOrEqual(testCase, max(abs(r.samples)), 1)
end

function testRepeatable(testCase)
f = @(V, I) V./I;
a = propagateUncertainty(f, [5 0.1], [0.02 0.001], Seed=3, Samples=1000);
b = propagateUncertainty(f, [5 0.1], [0.02 0.001], Seed=3, Samples=1000);
verifyEqual(testCase, a.mcStd, b.mcStd)
end

% ---- 書き方 ----
function testFormat(testCase)
verifyEqual(testCase, formatUncertainty(50.0052, 0.5384, "Ω"), "(50.01 ± 0.54) Ω")
verifyEqual(testCase, formatUncertainty(1234.5, 98.7), "(1235 ± 99)")
verifyEqual(testCase, formatUncertainty(1234.5, 187), "(1230 ± 190)")
verifyEqual(testCase, formatUncertainty(0.123456, 0.000999), "(0.1235 ± 0.0010)")
end

% ---- まちがった入力 ----
function testErrors(testCase)
verifyError(testCase, @() propagateUncertainty(@(V, I) V/I, [5 0.1], [0.02 0.001]), "propagateUncertainty:formula")
verifyError(testCase, @() propagateUncertainty(@(V, I) V./I, [5 0.1], 0.02), "propagateUncertainty:size")
verifyError(testCase, @() propagateUncertainty(@(a, b) a + b, [1 2], [1 1], Correlation=[1 2; 2 1]), ...
    "propagateUncertainty:correlation")
verifyError(testCase, @() propagateUncertainty(@(a, b) a + b, [1 2], [1 1], ...
    Correlation=[1 0.5; 0.5 1], Distribution="uniform"), "propagateUncertainty:uniformCorrelation")
end
