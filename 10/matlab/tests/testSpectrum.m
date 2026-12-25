function tests = testSpectrum
%TESTSPECTRUM 関数が正しく動くかを確かめる自動テスト
%   このフォルダーの 1 つ上（main.m のある所）で runtests("tests") と打つ。
%   関数を書きかえたら、もう一度動かして、全部「成功」になるか見る。
%
% ずんだもんmatlab研究室 10本目「FFT で周波数を調べる」（説明用の例）
tests = functiontests(localfunctions);
end

function setupOnce(testCase)
root = fileparts(fileparts(mfilename("fullpath")));
testCase.applyFixture(matlab.unittest.fixtures.PathFixture(root));
[testCase.TestData.x, testCase.TestData.Fs] = readSignal(fullfile(root, "sensor.csv"));
end

function setup(testCase)
folder = testCase.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture);
testCase.TestData.file = fullfile(folder.Folder, "sample.csv");
end

% ---- 動画の数 ----
function testVideoSignal(testCase)
verifyEqual(testCase, testCase.TestData.Fs, 1000, RelTol=1e-9)
[f, A] = amplitudeSpectrum(testCase.TestData.x, testCase.TestData.Fs);
verifyNumElements(testCase, A, 501)
verifyEqual(testCase, f(A > 0.3), [5; 50], AbsTol=1e-6)
verifyEqual(testCase, A(A > 0.3), [1; 0.5], AbsTol=1e-3)
end

function testHalfSecondLeaks(testCase)
[f, A] = amplitudeSpectrum(testCase.TestData.x(1:500), testCase.TestData.Fs);
verifyEqual(testCase, f(A > 0.3), [2; 4; 6; 50], AbsTol=1e-6)
verifyEqual(testCase, A(A > 0.3), [0.303; 0.707; 0.579; 0.500], AbsTol=1e-3)
end

function testAliasing(testCase)
t = (0:79)'/80;                                     % 1 秒に 80 回では、50 Hz が 30 Hz に見える
[f, A] = amplitudeSpectrum(sin(2*pi*50*t), 80);
verifyEqual(testCase, f(A > 0.3), 30, AbsTol=1e-9)
end

% ---- 答えがわかっている波 ----
function testOddNumberOfPoints(testCase)
[f, A] = amplitudeSpectrum(3*cos(2*pi*(0:8)'*4/9), 9);   % いちばん右の目盛り（4 Hz）の波
verifyEqual(testCase, f, (0:4)', AbsTol=1e-12)
verifyEqual(testCase, A, [0; 0; 0; 0; 3], AbsTol=1e-12)
end

function testMeanAndNyquist(testCase)
x = 2 + (-1).^(0:99)';                              % 平均 2 と、1 点ごとに行き来する波
[~, A] = amplitudeSpectrum(x, 100, RemoveMean=false);
verifyEqual(testCase, A([1 end]), [2; 1], AbsTol=1e-12)
[~, A] = amplitudeSpectrum(x, 100);
verifyEqual(testCase, A([1 end]), [0; 1], AbsTol=1e-12)
end

function testReadsBetweenGridPoints(testCase)
t = (0:499)'/1000;                                  % 0.5 秒：目盛りは 2 Hz
for f0 = [40 40.3 40.7 41 41.5]
    [f, A] = amplitudeSpectrum(0.8*sin(2*pi*f0*t + 1), 1000, Window="hann");
    P = findSpectralPeaks(f, A, 0.4);
    verifySize(testCase, P, [1 4])
    verifyEqual(testCase, P.frequency, f0, AbsTol=0.05)
    verifyEqual(testCase, P.amplitude, 0.8, RelTol=0.05)
end
end

function testMinDistanceKeepsHigherPeak(testCase)
A = [0 1 0 3 0 0 0 2 0]';
P = findSpectralPeaks((0:8)', A, 0.5, MinDistance=3);
verifyEqual(testCase, P.gridFrequency, [3; 7])
end

% ---- ウェルチ法（数の並びは、別の計算（Python の SciPy の signal.welch）と比べる） ----
function testWelchMatchesSciPy(testCase)
[W, info] = welchSpectrum(testCase.TestData.x, testCase.TestData.Fs, 0.2);
verifyEqual(testCase, info.segments, 9)
verifyEqual(testCase, W.f([2 11]), [5; 50], AbsTol=1e-6)
verifyEqual(testCase, W.psd([2 11]), [0.0666687613329; 0.0166648394637], RelTol=1e-9)
verifyEqual(testCase, info.dof, 17.1529411764706, RelTol=1e-9)
end

function testWelchIntervalHoldsTruth(testCase)
rng(1, "twister")
inside = 0;
total = 0;
for k = 1:40                                        % 標準偏差 2 のばらつき。密度は 2*4/100 = 0.08
    W = welchSpectrum(2*randn(6000, 1), 100, 1);
    in = W.lower(3:end-2) <= 0.08 & W.upper(3:end-2) >= 0.08;
    inside = inside + nnz(in);
    total  = total + numel(in);
end
verifyEqual(testCase, inside/total, 0.95, AbsTol=0.02)
end

function testResonanceShape(testCase)
f = (0:0.5:200)';
[f0, width] = fitResonance(f, 3./((f - 79.8).^2 + 2.5^2));          % 山が 79.8 Hz、半分の高さの幅が 5 Hz
verifyEqual(testCase, [f0 width], [79.8 5], AbsTol=1e-9)
verifyError(testCase, @() fitResonance(f, double(f == 80)), "fitResonance:tooFewPoints")
end

function testWelchPowerOfSine(testCase)
t = (0:9999)'/1000;
W = welchSpectrum(0.6*sin(2*pi*30*t), 1000, 1);
verifyEqual(testCase, sum(W.psd)*W.f(2), 0.6^2/2, RelTol=1e-6)
end

% ---- 形のおかしいデータ ----
function testGapInRecord(testCase)
writelines(["time,volt" "0,1" "0.1,2" "0.2,1" "0.5,2" "0.6,1"], testCase.TestData.file)
verifyError(testCase, @() readSignal(testCase.TestData.file), "readSignal:gap")
end

function testMissingValueAndColumn(testCase)
writelines(["time,volt" "0,1" "0.1," "0.2,1" "0.3,2"], testCase.TestData.file)
verifyError(testCase, @() readSignal(testCase.TestData.file), "readSignal:missingValue")
verifyError(testCase, @() readSignal(testCase.TestData.file, ValueColumn="acc"), "readSignal:missingColumn")
end

function testSegmentTooLong(testCase)
verifyError(testCase, @() welchSpectrum(randn(100, 1), 100, 2), "welchSpectrum:segmentLength")
end
