function tests = testGaps
%TESTGAPS 関数が正しく動くかを確かめる自動テスト
%   このフォルダーの 1 つ上（main.m のある所）で runtests("tests") と打つ。
%
% ずんだもんmatlab研究室 15本目「測ったデータの欠け（NaN）の扱い」（説明用の例）
tests = functiontests(localfunctions);
end

function setupOnce(testCase)
root = fileparts(fileparts(mfilename("fullpath")));
testCase.applyFixture(matlab.unittest.fixtures.PathFixture(root));
testCase.TestData.root = root;
testCase.TestData.t = 0:10;                                                       % 動画のデータ
testCase.TestData.x = [20.1 20.5 NaN 21.4 21.8 NaN NaN 23.0 23.5 23.9 24.2];
end

% ---- 動画の数 ----
function testVideoGaps(testCase)
G = gapReport(testCase.TestData.t, testCase.TestData.x);
verifyEqual(testCase, G.first, [3; 6])
verifyEqual(testCase, G.nMissing, [1; 2])
verifyEqual(testCase, [G.from G.to G.gap], [1 3 2; 4 7 3])
end

function testVideoFill(testCase)
[y, filled] = fillShortGaps(testCase.TestData.t, testCase.TestData.x, Inf);
verifyEqual(testCase, y([3 6 7])', [20.95 22.2 22.6], AbsTol=1e-12)
verifyEqual(testCase, find(filled)', [3 6 7])
verifyEqual(testCase, mean(testCase.TestData.x, "omitnan"), 22.3, AbsTol=1e-12)
end

% ---- 長い欠けと端は残す ----
function testLongGapStays(testCase)
[y, filled] = fillShortGaps(testCase.TestData.t, testCase.TestData.x, 2);
verifyEqual(testCase, y(3), 20.95, AbsTol=1e-12)
verifyTrue(testCase, all(isnan(y(6:7))))
verifyEqual(testCase, nnz(filled), 1)
end

function testEndsStay(testCase)
x = [NaN 1 2 NaN 4 NaN];
G = gapReport(0:5, x);
verifyEqual(testCase, G.place, ["始め"; "途中"; "終わり"])
y = fillShortGaps(0:5, x, Inf);
verifyEqual(testCase, y', [NaN 1 2 3 4 NaN])
end

function testNoGap(testCase)
verifyEqual(testCase, height(gapReport(1:3, [1 2 3])), 0)
[y, filled] = fillShortGaps(1:3, [1 2 3], 5);
verifyEqual(testCase, y', [1 2 3])
verifyFalse(testCase, any(filled))
end

function testUnevenTime(testCase)
% 間隔がばらばらでも、実際の時刻で直線を引く
y = fillShortGaps([0 1 4], [0 NaN 8], Inf);
verifyEqual(testCase, y(2), 2, AbsTol=1e-12)
end

% ---- 行そのものがない時刻 ----
function testInsertMissingRows(testCase)
[t, x, n] = insertMissingRows([0 1 4 5], [10 11 14 15], 1);
verifyEqual(testCase, t', 0:5)
verifyEqual(testCase, x', [10 11 NaN NaN 14 15])
verifyEqual(testCase, n, 2)
end

function testWrongInterval(testCase)
verifyError(testCase, @() insertMissingRows([0 1.5 3], 1:3, 1), "insertMissingRows:notRegular")
end

function testRepeatedTime(testCase)
verifyError(testCase, @() insertMissingRows([0 1 1 2], 1:4, 1), "insertMissingRows:timeOrder")
end

% ---- 埋め方のくらべ ----
function testCompareOnStraightLine(testCase)
% まっすぐ増える値なら、直線で埋めるとぴったり。直前の値で埋めると、1 つ目は 1、2 つ目は 2 ずれる
C = compareFillMethods(0:20, 0:20, 2, ["linear" "previous"]);
verifyEqual(testCase, C.rmse, [0; sqrt((1 + 4)/2)], AbsTol=1e-10)
verifyEqual(testCase, C.gap, [3; 3])
end

function testRoomData(testCase)
T = readtable(fullfile(testCase.TestData.root, "room.csv"));
x = standardizeMissing(T.temp, -999);
[t, x, n] = insertMissingRows(T.time, x, 1);
verifyEqual(testCase, [numel(t) n nnz(isnan(x))], [181 4 23])
G = gapReport(t, x);
verifyEqual(testCase, G.nMissing', [2 1 4 3 13])
end
