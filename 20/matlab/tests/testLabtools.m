function tests = testLabtools
%TESTLABTOOLS 道具箱の関数が正しく動くかを確かめる自動テスト
%   このフォルダーの 1 つ上（main.m のある所）で runtests("tests") と打つ。
%
% ずんだもんmatlab研究室 20本目「関数ファイルを作る」（説明用の例）
tests = functiontests(localfunctions);
end

function setupOnce(testCase)
root = fileparts(fileparts(mfilename("fullpath")));   % +labtools の 1 つ上を検索パスに入れる
testCase.applyFixture(matlab.unittest.fixtures.PathFixture(root));
end

% ---- 動画の答え ----
function testVideoVoltage(testCase)
x = [5.01 4.99 5.02 5.00 4.98 5.01 5.03 5.00 4.99 5.01 ...
     5.00 5.02 4.97 5.01 5.00 4.99 5.02 5.00 5.01 4.98];
[m, s, se] = labtools.spread(x);
verifyEqual(testCase, [m s se], [5.0020 0.015424 0.0034489], AbsTol=1e-6)
end

function testVideoSamples(testCase)
data = {[10.2 9.8 10.5], [12.1 12.6 11.9 12.4], [11.0 11.3 10.8 11.1 11.2]};
T = labtools.summarize(data, ["A" "B" "C"]);
verifyEqual(testCase, round(T.mean, 2), [10.17; 12.25; 11.08])
verifyEqual(testCase, round(T.std, 2), [0.35; 0.31; 0.19])
verifyEqual(testCase, round(T.se, 2), [0.20; 0.16; 0.09])
verifyEqual(testCase, T.n, [3; 4; 5])
end

% ---- 信頼区間（t 分布の表の値と比べる） ----
function testIntervalAgainstTTable(testCase)
for c = [2 12.706; 5 2.776; 20 2.093].'              % 個数 n と、95% の t の値（自由度 n-1）
    [~, ~, se, d] = labtools.spread(1:c(1));
    verifyEqual(testCase, d.halfWidth/se, c(2), AbsTol=5e-4)
end
[~, ~, se, d] = labtools.spread(1:5, Confidence=0.99);
verifyEqual(testCase, d.halfWidth/se, 4.604, AbsTol=5e-4)
end

function testCompareAgainstScipy(testCase)
% Python の SciPy（ttest_ind、equal_var=False）で求めた値と比べる
R = labtools.compare([11.0 11.3 10.8 11.1 11.2], [12.1 12.6 11.9 12.4]);
verifyEqual(testCase, [R.difference R.df R.low R.high], [1.17 4.782233 0.706958 1.633042], AbsTol=1e-5)
verifyFalse(testCase, R.includesZero)
R = labtools.compare([1 2 3], [1 2 3.1]);
verifyTrue(testCase, R.includesZero)
end

% ---- 入力のまちがい ----
function testMissingValueIsRemoved(testCase)
[m, ~, ~, d] = verifyWarning(testCase, @() labtools.spread([1 NaN 3]), "labtools:missingValue");
verifyEqual(testCase, [m d.n d.missing], [2 2 1])
end

function testBadInput(testCase)
verifyError(testCase, @() labtools.spread([1 2; 3 4]), "labtools:notOneSample")
verifyError(testCase, @() labtools.spread(5), "labtools:tooFewValues")
verifyError(testCase, @() labtools.spread([1 Inf]), "labtools:infinite")
verifyError(testCase, @() labtools.summarize({[1 2], [3 4]}, "A"), "labtools:nameCount")
verifyError(testCase, @() labtools.compare([1 1], [2 2]), "labtools:noSpread")
end

function testPrivateIsHidden(testCase)
verifyEmpty(testCase, which("tValue"))                % 外からは見つからない
end

% ---- ひな型 ----
function testNewFunctionRuns(testCase)
f = testCase.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture);
files = labtools.newFunction("zmDemoFunction", f.Folder);
verifyTrue(testCase, all(isfile(files)))
testCase.applyFixture(matlab.unittest.fixtures.PathFixture(f.Folder));
verifyEqual(testCase, zmDemoFunction([1 2 6]), 3)
result = runtests(files(2));                          % できたテストも、そのまま通る
verifyTrue(testCase, all([result.Passed]))
verifyError(testCase, @() labtools.newFunction("zmDemoFunction", f.Folder), "labtools:fileExists")
end

function testNewFunctionNames(testCase)
f = testCase.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture);
verifyError(testCase, @() labtools.newFunction("2nd-try", f.Folder), "labtools:badName")
verifyWarning(testCase, @() labtools.newFunction("mean", f.Folder), "labtools:nameTaken");
end
