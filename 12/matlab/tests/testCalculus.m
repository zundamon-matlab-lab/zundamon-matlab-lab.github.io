function tests = testCalculus
%TESTCALCULUS 関数が正しく動くかを確かめる自動テスト
%   このフォルダーの 1 つ上（main.m のある所）で runtests("tests") と打つ。
%   関数を書きかえたら、もう一度動かして、全部「成功」になるか見る。
%
% ずんだもんmatlab研究室 12本目「測定データを積分・微分する」（説明用の例）
tests = functiontests(localfunctions);
end

function setupOnce(testCase)
root = fileparts(fileparts(mfilename("fullpath")));
testCase.applyFixture(matlab.unittest.fixtures.PathFixture(root));
end

% ---- 動画の数 ----
function testVideoEnergy(testCase)
P = [0 20 40 60 60 60 60 60 40 20 0];
R = integrateSignal(0:10, P);
verifyEqual(testCase, R.once', [0 10 40 90 150 210 270 330 380 410 420], AbsTol=1e-9)
R = integrateSignal(0:0.5:5, P);                       % 同じ数を 0.5 秒ごとに測ったとき
verifyEqual(testCase, R.once(end), 210, AbsTol=1e-9)
end

function testVideoDrift(testCase)
t = 0:0.5:60;                                          % 加速度のずれ 0.01 → 60 秒で 0.6 m/s、18 m
R = integrateSignal(t, 0.01*ones(size(t)));
verifyEqual(testCase, [R.once(end) R.twice(end)], [0.6 18], AbsTol=1e-9)
end

function testVideoVelocity(testCase)
t = (0:0.1:2)';                                        % 台車の位置 0.5 t^2 → 速度は時刻と同じ数
v = differentiateSignal(t, 0.5*t.^2, 0.4);
verifyEqual(testCase, v, t, AbsTol=1e-9)               % gradient では、両端が 0.05 と 1.95 だった
end

% ---- 積分：ずれと不確かさ ----
function testOffsetIsRemoved(testCase)
t = (0:400)'/100;
x = 0.3 + (t > 1 & t < 3);                             % 1〜3 秒だけ 1。ずっと 0.3 のずれ
[R, info] = integrateSignal(t, x, [0 1; 3 4]);
verifyEqual(testCase, info.offset, 0.3, AbsTol=1e-12)
verifyEqual(testCase, R.once(end), 1.99, AbsTol=1e-9)
verifyEqual(testCase, R.onceError(end), 0, AbsTol=1e-12)
end

function testIntegralErrorIsRealistic(testCase)
rng(3, "twister")
t = (0:0.02:10)';
last = zeros(400, 2);
for k = 1:400                                          % ばらつきだけのデータを 400 回積分する
    R = integrateSignal(t, 0.1 + 0.05*randn(size(t)), [0 2]);
    last(k, :) = [R.once(end) R.twice(end)];
end
verifyEqual(testCase, std(last), [0.04449 0.18377], RelTol=0.12)     % 見積もりの式の値
verifyEqual(testCase, [R.onceError(end) R.twiceError(end)], [0.04449 0.18377], RelTol=0.2)
end

% ---- 微分：不確かさと窓の幅 ----
function testUnevenSampling(testCase)
rng(4, "twister")
t = cumsum(0.05 + 0.1*rand(60, 1));                    % 間隔がばらばらでも、2 次の式なら正確
v = differentiateSignal(t, 3 - 2*t + 4*t.^2, 1);
verifyEqual(testCase, v, -2 + 8*t, AbsTol=1e-8)
end

function testDerivativeErrorIsRealistic(testCase)
rng(5, "twister")
t = (0:400)'/100;
[~, vError, noise] = differentiateSignal(t, 5*t + 0.002*randn(size(t)), 0.2);
verifyEqual(testCase, noise, 0.002, RelTol=0.1)
gain = 0;                                              % 1 点だけ動かしたときの傾きの動きを、2 乗して足す
for k = 1:41
    gain = gain + differentiateSignal(t(1:41), double((1:41)' == k), 0.2).^2;
end
verifyEqual(testCase, vError([1:20 end-19:end]), noise*sqrt(gain([1:20 end-19:end])), RelTol=1e-6)
end

function testChosenWindowIsNearBest(testCase)
rng(6, "twister")
t = (0:0.01:10)';
x = 0.2*sin(2*pi*0.4*t) + 0.002*randn(size(t));
truth = 0.2*2*pi*0.4*cos(2*pi*0.4*t);
windows = [0.1 0.2 0.3 0.4 0.5 0.7 1 1.5];
window = chooseDerivativeWindow(t, x, windows);
actual = arrayfun(@(w) sqrt(mean((differentiateSignal(t, x, w) - truth).^2)), windows);
verifyLessThanOrEqual(testCase, actual(windows == window), 1.3*min(actual))
end

% ---- まちがった入力 ----
function testBadInput(testCase)
verifyError(testCase, @() integrateSignal([0 2 1], [1 1 1]), "integrateSignal:timeOrder")
verifyError(testCase, @() integrateSignal(0:9, ones(1, 10), [20 30]), "integrateSignal:tooFewRestPoints")
verifyError(testCase, @() differentiateSignal(0:9, 0:9, 1), "differentiateSignal:tooFewPoints")
verifyError(testCase, @() differentiateSignal(0:9, 0:9, 20), "differentiateSignal:windowTooLong")
end
