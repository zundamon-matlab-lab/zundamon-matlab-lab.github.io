function tests = testSmoothing
%TESTSMOOTHING 関数が正しく動くかを確かめる自動テスト
%   このフォルダーの 1 つ上（main.m のある所）で runtests("tests") と打つ。
%   関数を書きかえたら、もう一度動かして、全部「成功」になるか見る。
%
% ずんだもんmatlab研究室 11本目「測定データのノイズを減らす」（説明用の例）
tests = functiontests(localfunctions);
end

function setupOnce(testCase)
root = fileparts(fileparts(mfilename("fullpath")));
testCase.applyFixture(matlab.unittest.fixtures.PathFixture(root));
testCase.TestData.root = root;
end

% ---- 動画の数 ----
function testSmallExample(testCase)
x = [1 2 10 3 4];
verifyEqual(testCase, smoothSignal(x, "mean", 3), [1.5; 13/3; 5; 17/3; 3.5], AbsTol=1e-12)
verifyEqual(testCase, smoothSignal(x, "median", 3), [1.5; 2; 3; 4; 3.5], AbsTol=1e-12)
end

function testVideoAmplitudes(testCase)
t = (0:999)'/1000;
x = sin(2*pi*5*t) + 0.5*sin(2*pi*50*t);
expected = [5 0.999 0.452; 20 0.984 0.005; 100 0.664 0.009];     % 窓の幅、5 Hz、50 Hz の振幅
for k = 1:3
    P = 2*abs(fft(smoothSignal(x, "mean", expected(k, 1))))/1000;
    verifyEqual(testCase, P([6 51])', expected(k, 2:3), AbsTol=1e-3)
end
end

% ---- 窓の幅の決め方 ----
function testGainFormula(testCase)
t = (0:1999)'/1000;
for f0 = [5 33 50]                                    % 式と、本当に波を通した結果が合うか
    y = smoothSignal(sin(2*pi*f0*t), "mean", 21);
    measured = 2*abs(mean(y(501:1500).*exp(-2i*pi*f0*t(501:1500))));
    verifyEqual(testCase, movingAverageGain(f0, 21, 1000), measured, AbsTol=1e-12)
end
verifyEqual(testCase, movingAverageGain([0 50], 20, 1000), [1 0], AbsTol=1e-12)
end

function testChooseWindow(testCase)
verifyEqual(testCase, chooseWindow(1000, 5, 0.98), 22)
verifyEqual(testCase, chooseWindow(1000, 5, 0.98, 50), 20)         % 動画と同じ幅になる
verifyEqual(testCase, chooseWindow(1000, 5, 0.90, 50), 40)         % 弱まってよいなら 2 周期ぶん
verifyError(testCase, @() chooseWindow(1000, 5, 0.98, 20), "chooseWindow:impossible")
end

% ---- 方法のくらべ方 ----
function testCompareSmoothers(testCase)
T = compareSmoothers(["mean" "median" "past"], 21, 1000, 5, 50, 0.02);
verifyEqual(testCase, T.keep_pct([1 3]), 100*movingAverageGain(5, 21, 1000)*[1; 1], AbsTol=1e-6)
verifyEqual(testCase, T.noise_pct(1), 100/sqrt(21), RelTol=0.05)   % ノイズは 1/√(点の数) になる
verifyEqual(testCase, T.spike_pct, [100/21; 0; 100/21], AbsTol=1e-9)
verifyEqual(testCase, T.delay_ms([1 3]), [0; 10], AbsTol=1e-6)     % 過去だけ：(21 - 1)/2 点の遅れ
end

function testQuadraticKeepsParabola(testCase)
x = (-20:20)'.^2;
verifyEqual(testCase, smoothSignal(x, "quadratic", 11), x, AbsTol=1e-9)
end

% ---- 飛び出た値 ----
function testRemoveVideoSpikes(testCase)
t = (0:999)'/1000;
s = sin(2*pi*5*t);
x = s;
x([201 531 801]) = [4 -4 4];
[y, isSpike] = removeSpikes(x, 5, MinDeviation=0.5);
verifyEqual(testCase, find(isSpike), [201; 531; 801])
verifyLessThan(testCase, max(abs(y - s)), 1e-3)                    % 移動中央値だけなら 0.031 ずれる
end

function testSameAsIsoutlier(testCase)
rng(2, "twister")
x = cumsum(randn(400, 1)) + 20*(rand(400, 1) > 0.97);
[~, isSpike] = removeSpikes(x, 11);
verifyEqual(testCase, isSpike, isoutlier(x, "movmedian", 11))
end

function testFlatAndEdges(testCase)
verifyEqual(testCase, removeSpikes(ones(20, 1), 5), ones(20, 1))   % ずっと同じ値なら、何も直さない
verifyEqual(testCase, removeSpikes([9; ones(19, 1)], 5), ones(20, 1))
end

% ---- まちがった入力 ----
function testWindowTooLong(testCase)
verifyError(testCase, @() smoothSignal(1:10, "mean", 11), "smoothSignal:windowTooLong")
end

function testReadSensorFile(testCase)
[x, Fs] = readSignal(fullfile(testCase.TestData.root, "sensor.csv"));
verifyNumElements(testCase, x, 1000)
verifyEqual(testCase, Fs, 1000, RelTol=1e-9)
end
