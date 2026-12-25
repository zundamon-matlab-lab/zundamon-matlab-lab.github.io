function tests = testRanking
%TESTRANKING 関数が正しく動くかを確かめる自動テスト
%   このフォルダーの 1 つ上（main.m のある所）で runtests("tests") と打つ。
%
% ずんだもんmatlab研究室 29本目「sort で並べ替える」（説明用の例）
tests = functiontests(localfunctions);
end

function setupOnce(testCase)
root = fileparts(fileparts(mfilename("fullpath")));
testCase.applyFixture(matlab.unittest.fixtures.PathFixture(root));
testCase.TestData.video = readtable(fullfile(root, "data", "samples.csv"), TextType="string");
end

% ---- 動画の答え ----
function testVideoOrder(testCase)
T = testCase.TestData.video;
[~, idx] = sort(T.strength, "descend");
verifyEqual(testCase, idx, [3; 5; 1; 4; 2])
R = rankSamples(T, "strength");
verifyEqual(testCase, R.name.', ["C" "E" "A" "D" "B"])
verifyEqual(testCase, R.temp.', [900 850 800 700 750])
verifyEqual(testCase, R.rank.', 1:5)
verifyEqual(testCase, R.row, idx)
end

function testVideoNames(testCase)
verifyEqual(testCase, sort(["run1" "run2" "run10"]), ["run1" "run10" "run2"])       % ふつうの sort
names = ["run1" "run10" "run2"];
verifyEqual(testCase, names(naturalOrder(names)), ["run1" "run2" "run10"])
end

% ---- 同じ値の順位 ----
function testTies(testCase)
x = [330 312 330 298 NaN];
verifyEqual(testCase, rankOf(x), [1 3 1 4 NaN])
verifyEqual(testCase, rankOf(x, Ties="dense"), [1 2 1 3 NaN])
verifyEqual(testCase, rankOf(x, Ties="mean"), [1.5 3 1.5 4 NaN])
verifyEqual(testCase, rankOf(x, Direction="ascend"), [3 2 3 1 NaN])
verifyTrue(testCase, all(isnan(rankOf([NaN NaN]))))
end

function testRankSumIsKept(testCase)
rng(2, "twister")
x = randi(20, 1, 50);                                % 同じ値がたくさんある並び
verifyEqual(testCase, sum(rankOf(x, Ties="mean")), 50*51/2)
end

% ---- 表の並べ替え ----
function testMissingGoesLastAndThenBy(testCase)
T = table(["a"; "b"; "c"; "d"], [5; NaN; 9; 5], [2; 1; 3; 1], VariableNames=["name" "x" "t"]);
R = rankSamples(T, "x", ThenBy="t");
verifyEqual(testCase, R.name.', ["c" "d" "a" "b"])
verifyEqual(testCase, R.rank.', [1 2 2 NaN])
R = rankSamples(T, "x", Direction="ascend");
verifyEqual(testCase, R.name(end), "b")              % 小さい順でも、欠けは最後
verifyEqual(testCase, sortrows(R, "row").name, T.name)   % もとの順に戻せる
end

% ---- 名前の自然な順番 ----
function testNaturalOrder(testCase)
names = ["B2"; "b10"; "a03"; "a3"; "a21b3"; "a21b12"; "a"];
verifyEqual(testCase, names(naturalOrder(names)), ["a"; "a03"; "a3"; "a21b3"; "a21b12"; "B2"; "b10"])
verifyEqual(testCase, naturalOrder(["C" "A" "B"]), [2 3 1])
end

% ---- 順位の確かさ ----
function testStabilityKnownCases(testCase)
S = rankStability([10; 0; NaN], [0.1; 0.1; 0.1]);    % 差がずっと大きい → いつも同じ順位
verifyEqual(testCase, S.pFirst, [1; 0; NaN])
verifyEqual(testCase, S.rankHigh, [1; 2; NaN])
S = rankStability([1; 0], [1; 1], Trials=100000);    % 1 位になる確率は、式で計算できる
expected = 0.5*erfc(-(1/sqrt(2))/sqrt(2));           % 差 1、差の標準偏差 √2 の正規分布
verifyEqual(testCase, S.pFirst(1), expected, AbsTol=0.01)
end

function testStabilityIsRepeatable(testCase)
a = rankStability([1; 2; 3], [1; 1; 1]);
verifyEqual(testCase, rankStability([1; 2; 3], [1; 1; 1]), a)
end

function testBadInput(testCase)
T = testCase.TestData.video;
verifyError(testCase, @() rankSamples(T, "weight"), "rankSamples:missingColumn")
verifyError(testCase, @() rankSamples(T, "name"), "rankSamples:notNumber")
verifyError(testCase, @() rankStability([1; 2], 1), "rankStability:sizeMismatch")
verifyError(testCase, @() rankStability([1; 2], [1; -1]), "rankStability:negative")
end
