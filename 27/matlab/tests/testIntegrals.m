function tests = testIntegrals
%TESTINTEGRALS 関数が正しく動くかを確かめる自動テスト
%   このフォルダーの 1 つ上（main.m のある所）で runtests("tests") と打つ。
%
% ずんだもんmatlab研究室 27本目「式を integral で積分する」（説明用の例）
tests = functiontests(localfunctions);
end

function setupOnce(testCase)
root = fileparts(fileparts(mfilename("fullpath")));
testCase.applyFixture(matlab.unittest.fixtures.PathFixture(root));
testCase.TestData.p = @(t) 10*(2*exp(-t/0.5)).^2;            % 動画の電力 [W]
end

% ---- 答えのわかる積分 ----
function testKnownIntegrals(testCase)
verifyEqual(testCase, integrateChecked(@(x) x.^2, 0, 1), 1/3, AbsTol=1e-12)
verifyEqual(testCase, integrateChecked(@sin, 0, pi), 2, AbsTol=1e-12)
verifyEqual(testCase, integrateChecked(@log, 0, 1), -1, AbsTol=1e-9)      % 0 で -Inf になる式
verifyEqual(testCase, integrateChecked(@(x) exp(-x.^2/2)/sqrt(2*pi), -Inf, Inf), 1, AbsTol=1e-10)
verifyEqual(testCase, integrateChecked(@(x) exp(x), -Inf, 0), 1, AbsTol=1e-10)
end

function testVideoEnergy(testCase)
p = testCase.TestData.p;
verifyEqual(testCase, integrateChecked(p, 0, 1), 10*(1 - exp(-4)), AbsTol=1e-10)    % 9.8168 J
verifyEqual(testCase, integrateChecked(p, 0, Inf), 10, AbsTol=1e-10)
end

function testNormalProbability(testCase)
g = @(v) exp(-(v - 5).^2/(2*0.02^2))/(0.02*sqrt(2*pi));      % 平均 5 V、標準偏差 0.02 V
verifyEqual(testCase, integrateChecked(g, 4.98, 5.02), erf(1/sqrt(2)), AbsTol=1e-10)
verifyEqual(testCase, integrateChecked(g, 5.05, Inf, Scale=0.02), erfc(2.5/sqrt(2))/2, AbsTol=1e-10)  % 0.0062
end

function testScalarOnlyFunctions(testCase)
verifyEqual(testCase, integrateChecked(@(x) x^2, 0, 1), 1/3, AbsTol=1e-12)          % 点の付け忘れ
verifyEqual(testCase, integrateChecked(@(t) 5, 0, 2), 10, AbsTol=1e-12)             % いつも同じ数
end

% ---- 見のがしを見つける ----
function testNarrowPeakIsFound(testCase)
pulse = @(t) exp(-((t - 3.3)/0.001).^2);
f = @() integrateChecked(pulse, 0, 10);
Q = verifyWarning(testCase, f, "integrateChecked:disagree");
verifyEqual(testCase, Q, 0.001*sqrt(pi), RelTol=1e-8)
end

function testBreaks(testCase)
step = @(t) double(t > 0.37);                                % 0.37 で急に 1 になる
[Q, r] = integrateChecked(step, 0, 1, Breaks=0.37);
verifyEqual(testCase, Q, 0.63, AbsTol=1e-12)
verifyTrue(testCase, ismember(0.37, r.breaks))
verifyError(testCase, @() integrateChecked(step, 1, 0), "integrateChecked:badInterval")
end

% ---- 何割かに届く時刻 ----
function testTimeToFraction(testCase)
[t, total] = timeToFraction(testCase.TestData.p, [0.5 0.95], Scale=0.5);
verifyEqual(testCase, total, 10, AbsTol=1e-9)
verifyEqual(testCase, t, -0.25*log([0.5 0.05]), AbsTol=1e-8)                        % 0.7489 秒
end

% ---- 測ったデータ ----
function testSamplesMatchVideo(testCase)
x = (0:0.1:1)';
r = integrateSamples(x, x.^2);
verifyEqual(testCase, r.value, 0.335, AbsTol=1e-12)          % 動画の trapz
verifyEqual(testCase, r.gridError, 0.335 - 1/3, AbsTol=1e-12)
verifyEqual(testCase, r.refined, 1/3, AbsTol=1e-12)          % 2 次式なら、ぴったりになる
r = integrateSamples((0:0.1:0.9)', (0:0.1:0.9)'.^2);         % 点の数が偶数でも動く
verifyEqual(testCase, r.value, 0.2445, AbsTol=1e-12)
end

function testNoiseError(testCase)
t = (0:0.05:2)';
r = integrateSamples(t, zeros(size(t)), Sigma=0.1);
rng(27, "twister")
trials = trapz(t, 0.1*randn(numel(t), 20000));               % ばらつきだけのデータを 2 万回
verifyEqual(testCase, r.noiseError, std(trials), RelTol=0.03)
verifyError(testCase, @() integrateSamples([0 1 1 2 3], 1:5), "integrateSamples:badData")
end

% ---- 2 つの変数 ----
function testRegion(testCase)
circle = {@(x) -sqrt(1 - x.^2), @(x) sqrt(1 - x.^2)};
verifyEqual(testCase, integrateRegion(@(x, y) ones(size(x)), [-1 1], circle{:}), pi, AbsTol=1e-6)
light = @(x, y) 2/pi*exp(-2*(x.^2 + y.^2));
verifyEqual(testCase, integrateRegion(light, [-1 1], circle{:}), 1 - exp(-2), AbsTol=1e-7)
verifyEqual(testCase, integrateRegion(@(x, y) x.*y, [0 2], 0, 3), 9, AbsTol=1e-10)
end
