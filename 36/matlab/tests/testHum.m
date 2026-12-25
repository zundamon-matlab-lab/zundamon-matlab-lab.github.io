function tests = testHum
%TESTHUM 関数が正しく動くかを確かめる自動テスト
%   このフォルダーの 1 つ上（main.m のある所）で runtests("tests") と打つ。
%   関数を書きかえたら、もう一度動かして、全部「成功」になるか見る。
%
% ずんだもんmatlab研究室 36本目「測定データの50 Hzの電源ノイズを取り除く」（説明用の例）
tests = functiontests(localfunctions);
end

function setupOnce(testCase)
root = fileparts(fileparts(mfilename("fullpath")));
testCase.applyFixture(matlab.unittest.fixtures.PathFixture(root));
testCase.TestData.D = readtable(fullfile(root, "data", "hum.csv"));
end

% ---- 動画と同じ信号 ----
function testFindsVideoHum(testCase)
[f0, H] = findMains(testCase.TestData.D.measured, 1000);
verifyEqual(testCase, f0, 50, AbsTol=0.02)
verifyEqual(testCase, H.harmonic, [1; 3])
verifyEqual(testCase, H.amplitude, [0.8; 0.2], AbsTol=0.02)
end

function testBothMethodsOnVideoSignal(testCase)
D = testCase.TestData.D;
rmse = @(y) sqrt(mean((y - D.truth).^2));
verifyEqual(testCase, rmse(D.measured), 0.587, AbsTol=1e-3)       % 動画と同じ信号の、かける前のずれ
y = D.measured;
for h = [1 3]
    [b, a] = designNotch(50*h, 2, 1000);
    y = filterForwardBackward(b, a, y);
end
verifyEqual(testCase, rmse(y), 0.0670, AbsTol=5e-4)               % SciPy でも同じ
verifyEqual(testCase, rmse(subtractSines(D.measured, 1000, 50, [1 3])), 0.0511, AbsTol=5e-4)
end

% ---- 係数とかけ方（別の計算（Python の SciPy の iirnotch・filtfilt）と比べる） ----
function testNotchMatchesSciPy(testCase)
[b, a] = designNotch(50, 2, 1000);
verifyEqual(testCase, b, [0.993755964953657 -1.89023617215271 0.993755964953657], AbsTol=1e-13)
verifyEqual(testCase, a, [1 -1.89023617215271 0.987511929907314], AbsTol=1e-13)
end

function testFilterMatchesSciPy(testCase)
[b, a] = designNotch(50, 2, 1000);
[y, pad] = filterForwardBackward(b, a, testCase.TestData.D.measured);
verifyEqual(testCase, pad, 1100)
verifyEqual(testCase, y([1 500 1001 2000]), ...
    [0.438545071687; 0.0532402754374; 0.646677319148; 0.402574313842], AbsTol=1e-9)
end

function testNotchGain(testCase)
[b, a] = designNotch(50, 2, 1000);
gain = @(f) abs(polyval(b, exp(2i*pi*f/1000))./polyval(a, exp(2i*pi*f/1000)));
verifyEqual(testCase, gain([0 50 500]), [1 0 1], AbsTol=1e-12)
verifyEqual(testCase, gain([49 51]), [1 1]/sqrt(2), AbsTol=0.01)  % 幅 2 Hz の両端で、およそ 0.7 倍
end

% ---- 遅れない・一定の値は変えない ----
function testZeroPhase(testCase)
t = (0:3999)'/1000;
[b, a] = designNotch(50, 4, 1000);
y = filterForwardBackward(b, a, sin(2*pi*3*t));
verifyEqual(testCase, y(1001:3000), sin(2*pi*3*t(1001:3000)), AbsTol=1e-3)
verifyEqual(testCase, filterForwardBackward(b, a, 5*ones(300, 1)), 5*ones(300, 1), AbsTol=1e-9)
end

% ---- 電源の周波数 ----
function testFindsSixtyHertz(testCase)
rng(1, "twister")
t = (0:4999)'/1000;
x = sin(2*pi*2*t) + 0.3*sin(2*pi*59.97*t) + 0.1*sin(2*pi*119.94*t) + 0.05*randn(size(t));
[f0, H] = findMains(x, 1000);
verifyEqual(testCase, f0, 59.97, AbsTol=0.02)
verifyEqual(testCase, H.harmonic, [1; 2])
end

function testNoHum(testCase)
rng(2, "twister")
[f0, H] = findMains(cumsum(randn(5000, 1))/50 + randn(5000, 1), 1000);
verifyTrue(testCase, isnan(f0))
verifyEmpty(testCase, H)
end

function testSubtractCorrectsFrequency(testCase)
t = (0:9999)'/1000;                                  % 電源が 49.98 Hz で、段差もある信号
s = 0.5*(t >= 3.217);
[y, f0, amplitude] = subtractSines(s + 0.8*sin(2*pi*49.98*t + 1), 1000, 50, 1);
verifyEqual(testCase, f0, 49.98, AbsTol=1e-3)
verifyEqual(testCase, amplitude, 0.8, AbsTol=2e-3)
verifyLessThan(testCase, max(abs(y - s)), 0.01)
end

% ---- まちがった入力 ----
function testBadInput(testCase)
verifyError(testCase, @() designNotch(600, 2, 1000), "designNotch:tooFast")
verifyError(testCase, @() filterForwardBackward(1, [1 -1.1], ones(50, 1)), "filterForwardBackward:unstable")
verifyError(testCase, @() findMains(ones(500, 1), 1000), "findMains:recordTooShort")
verifyError(testCase, @() subtractSines(ones(50, 1), 1000, 50, 1), "subtractSines:recordTooShort")
end
