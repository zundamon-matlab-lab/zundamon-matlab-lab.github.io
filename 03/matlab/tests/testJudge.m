function tests = testJudge
%TESTJUDGE 関数が正しく動くかを確かめる自動テスト
%   このフォルダーの 1 つ上（main.m のある所）で runtests("tests") と打つ。
%
% ずんだもんmatlab研究室 3本目「繰り返しと条件分岐」（説明用の例）
tests = functiontests(localfunctions);
end

function setupOnce(testCase)
root = fileparts(fileparts(mfilename("fullpath")));
testCase.applyFixture(matlab.unittest.fixtures.PathFixture(root));
read = @(name) readtable(fullfile(root, "data", name), TextType="string", Encoding="UTF-8");
testCase.TestData.T = read("measurements.csv");
testCase.TestData.limits = read("limits.csv");
end

% ---- 動画の答え ----
function testVideoJudge(testCase)
code = arrayfun(@(s) judgeValue(s, 60, Inf), [85 40 72]);
verifyEqual(testCase, code, ["ok" "low" "ok"])
end

function testVideoGrade(testCase)
names = ["不合格" "合格" "よくできました"];
verifyEqual(testCase, gradeScore([85 75 50], [60 80], names), ["よくできました" "合格" "不合格"])
end

function testVideoLoops(testCase)
s = 0;
for k = 1:100
    s = s + k;
end
verifyEqual(testCase, s, 5050)
verifyEqual(testCase, find(mod(1:10, 3) == 0), [3 6 9])
end

% ---- 境目 ----
function testBorderBelongsToPass(testCase)
verifyEqual(testCase, judgeValue(60, 60, 80), "ok")
verifyEqual(testCase, judgeValue(80, 60, 80), "ok")
verifyEqual(testCase, judgeValue(80.001, 60, 80), "high")
verifyEqual(testCase, judgeValue(NaN, 60, 80), "missing")
verifyEqual(testCase, gradeScore([59.9 60 80 NaN], [60 80], ["C" "B" "A"]), ["C" "B" "A" "なし"])
end

% ---- 表の判定 ----
function testLoopAndVectorAgree(testCase)
limits = testCase.TestData.limits;
rng(1, "twister")
T = table("s" + (1:200).', 10 + 0.05*randn(200, 1), 100 + 2*randn(200, 1), 24.5 + 0.5*randn(200, 1), ...
    VariableNames=["sample" "diameter" "resistance" "mass"]);
T.mass(3:7:end) = NaN;
T.diameter(5) = 10.05;                       % ちょうど上限
verifyEqual(testCase, judgeTable(T, limits, Method="loop"), judgeTable(T, limits, Method="vector"))
end

function testExampleData(testCase)
J = judgeTable(testCase.TestData.T, testCase.TestData.limits);
bad = J(J.code ~= "ok", :);
verifyEqual(testCase, bad.sample, ["S03"; "S04"; "S06"; "S07"])
verifyEqual(testCase, bad.code, ["high"; "low"; "missing"; "high"])
verifySubstring(testCase, bad.reason(1), "上限 10.05 mm より大きい")
end

function testPassRate(testCase)
code = [repmat("ok", 8, 1); "low"; "high"; "missing"];
J = table(repmat("a", 11, 1), code, VariableNames=["item" "code"]);
R = summarizeJudge(J, "item");
verifyEqual(testCase, [R.measured R.passed R.missing R.passRate], [10 8 1 0.8])
verifyEqual(testCase, [R.low95 R.high95], [0.4902 0.9433], AbsTol=1e-4)   % 10 個中 8 個の区間（Python で別に計算）
end

% ---- 早く終わる条件 ----
function testSettled(testCase)
[index, value] = findSettled([1 5 9 10 10 10 99], 0, 3);
verifyEqual(testCase, [index value], [6 10])
index = findSettled([1 2 NaN 2 2], 0, 2);
verifyEqual(testCase, index, 5)
index = findSettled(1:10, 0.5, 2);
verifyTrue(testCase, isnan(index))
end

% ---- まちがった入力 ----
function testBadInput(testCase)
T = testCase.TestData.T;
limits = testCase.TestData.limits;
verifyError(testCase, @() judgeTable(removevars(T, "mass"), limits), "judgeTable:missingColumn")
wrong = limits;
wrong.lower(1) = 11;
verifyError(testCase, @() judgeTable(T, wrong), "judgeTable:badLimits")
T.mass = string(T.mass);
verifyError(testCase, @() judgeTable(T, limits), "judgeTable:notNumber")
verifyError(testCase, @() gradeScore(50, [80 60], ["a" "b" "c"]), "gradeScore:badBorders")
verifyError(testCase, @() gradeScore(50, [60 80], ["a" "b"]), "gradeScore:nameCount")
end
