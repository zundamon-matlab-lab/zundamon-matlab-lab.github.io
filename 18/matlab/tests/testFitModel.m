function tests = testFitModel
%TESTFITMODEL 関数が正しく動くかを確かめる自動テスト
%   このフォルダーの 1 つ上（main.m のある所）で runtests("tests") と打つ。
%
% ずんだもんmatlab研究室 18本目「データに式を当てはめる」（説明用の例）
tests = functiontests(localfunctions);
end

function setupOnce(testCase)
root = fileparts(fileparts(mfilename("fullpath")));
testCase.applyFixture(matlab.unittest.fixtures.PathFixture(root));
D = readtable(fullfile(root, "data", "motor.csv"));
testCase.TestData.t = D.time;
testCase.TestData.w = D.speed;
testCase.TestData.model = @(p, t) p(1).*(1 - exp(-t./p(2)));
end

% ---- 動画の数 ----
function testVideoAnswer(testCase)
D = testCase.TestData;
fit = fitModel(D.model, D.t, D.w, [40 1]);
verifyEqual(testCase, fit.p, [50.48 0.537], AbsTol=[0.005 0.0005])
verifyEqual(testCase, fit.sse, 9.8187, AbsTol=5e-5)
end

% ---- 別の計算（Python の SciPy の curve_fit）で求めた値と比べる ----
function testStandardErrors(testCase)
D = testCase.TestData;
P = fitModel(D.model, D.t, D.w, [40 1]).parameters;
verifyEqual(testCase, P.estimate, [50.47578855; 0.53677631], RelTol=1e-6)
verifyEqual(testCase, P.se, [0.43554063; 0.01930472], RelTol=1e-5)
verifyEqual(testCase, P.low, [49.51717008; 0.49428691], RelTol=1e-6)
verifyEqual(testCase, P.high, [51.43440701; 0.57926570], RelTol=1e-6)
end

function testWeights(testCase)
D = testCase.TestData;
fit = fitModel(D.model, D.t, D.w, [40 1], Sigma=0.5 + 0.02*D.w);
verifyEqual(testCase, fit.parameters.estimate, [50.67566747; 0.55262741], RelTol=1e-6)
verifyEqual(testCase, fit.parameters.se, [0.50196828; 0.01841254], RelTol=1e-5)
fit = fitModel(D.model, D.t, D.w, [40 1], Sigma=0.8, AbsoluteSigma=true);
verifyEqual(testCase, fit.parameters.se, [0.36879756; 0.01634643], RelTol=1e-5)
end

function testTwoTimeConstants(testCase)
D = testCase.TestData;
model = @(p, t) p(1).*(1 - (p(2).*exp(-t./p(2)) - p(3).*exp(-t./p(3)))./(p(2) - p(3)));
fit = fitModel(model, D.t, D.w, startGrid([40 60], [0.3 1], 0.05));
verifyEqual(testCase, fit.p, [50.05956836 0.47718149 0.04734602], RelTol=1e-5)
verifyEqual(testCase, fit.parameters.se, [0.37290107; 0.02666331; 0.01697526], RelTol=1e-4)
one = fitModel(D.model, D.t, D.w, [40 1]);
C = compareModels({one, fit}, ["one" "two"]);
verifyEqual(testCase, C.aicc, [3.08033698; 5.01807667], AbsTol=1e-6)
verifyEqual(testCase, string(C.Properties.RowNames), ["two"; "one"])
end

% ---- 答えがわかっている例 ----
function testStraightLineMatchesPolyfit(testCase)
x = (1:8)';
y = [2.1 3.9 6.2 7.8 10.1 12.2 13.8 16.1]';
fit = fitModel(@(p, x) p(1)*x + p(2), x, y, [1 1]);
[q, S] = polyfit(x, y, 1);
rInv = S.R \ eye(2);
verifyEqual(testCase, fit.p, q, AbsTol=1e-6)
verifyEqual(testCase, fit.parameters.se, S.normr/sqrt(S.df)*sqrt(sum(rInv.^2, 2)), RelTol=1e-6)
end

function testSeveralStartsAvoidWrongValley(testCase)
% 波の当てはめは、初めの周波数がずれていると別のくぼみに落ちる
t = linspace(0, 1, 60)';
wave = @(p, t) p(1)*sin(2*pi*p(2)*t);
y = wave([1 7], t);
bad = fitModel(wave, t, y, [1 3]);
good = fitModel(wave, t, y, startGrid(1, 2.2:0.5:12));
verifyGreaterThan(testCase, bad.sse, 1)
verifyEqual(testCase, good.p(2), 7, AbsTol=1e-6)
end

function testJacobian(testCase)
J = numericJacobian(@(p, x) p(1)*x.^p(2), [2 3], [1; 2]);
verifyEqual(testCase, J, [1 0; 8 16*log(2)], AbsTol=1e-7)
end

function testStartGrid(testCase)
verifyEqual(testCase, startGrid([1 2], [5 6 7]), [1 5; 2 5; 1 6; 2 6; 1 7; 2 7])
verifyEqual(testCase, startGrid([1 2 3]), [1; 2; 3])
end

% ---- うまくいかない場合と、まちがった入力 ----
function testNotIdentifiable(testCase)
% a と b をかけた数しか決まらない式
f = @() fitModel(@(p, x) p(1)*p(2)*x, (1:5)', 2*(1:5)', [1 1]);
fit = verifyWarning(testCase, f, "fitModel:notIdentifiable");
verifyTrue(testCase, all(isnan(fit.parameters.se)))
end

function testBadInputs(testCase)
D = testCase.TestData;
verifyError(testCase, @() fitModel(D.model, D.t, D.w(1:5), [40 1]), "fitModel:sizeMismatch")
verifyError(testCase, @() fitModel(D.model, D.t(1:2), D.w(1:2), [40 1]), "fitModel:tooFewPoints")
verifyError(testCase, @() fitModel(@(p, t) p(1)*sum(t), D.t, D.w, [40 1]), "fitModel:modelSize")
end
