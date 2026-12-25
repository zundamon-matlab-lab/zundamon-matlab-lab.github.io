function tests = testEvents
%TESTEVENTS 関数が正しく動くかを確かめる自動テスト
%   このフォルダーの 1 つ上（main.m のある所）で runtests("tests") と打つ。
%
% ずんだもんmatlab研究室 6本目「条件でデータを探す」（説明用の例）
tests = functiontests(localfunctions);
end

function setupOnce(testCase)
root = fileparts(fileparts(mfilename("fullpath")));
testCase.applyFixture(matlab.unittest.fixtures.PathFixture(root));
testCase.TestData.root = root;
end

% ---- 動画の数 ----
function testVideoFirstTime(testCase)
% 60 ℃以下を最初に記録したのは、ふたなし 15 分・ふたあり 20 分
T = readtable(fullfile(testCase.TestData.root, "coffee2.csv"));
open = findEvents(T.time, T.open, 60);
lid  = findEvents(T.time, T.lid, 60);
verifyEqual(testCase, [open.tRecorded lid.tRecorded], [15 20])
verifyEqual(testCase, [open.tStart lid.tStart], [10.5 17.5], AbsTol=1e-12)    % 直線でつないだ時刻
verifyTrue(testCase, open.cutAtEnd && lid.cutAtEnd)
verifyEqual(testCase, open.nPoints, nnz(T.open <= 60))
end

function testNothingFound(testCase)
T = readtable(fullfile(testCase.TestData.root, "coffee2.csv"));
E = findEvents(T.time, T.open, 30);              % 動画の limit = 30：合うものがない
verifyEqual(testCase, height(E), 0)
verifyEqual(testCase, eventNumber(T.time, E), zeros(7, 1))
end

% ---- 答えを手で計算できる形 ----
function testTriangle(testCase)
E = findEvents(0:4, [10 6 2 6 10], 4);           % 6 → 2 → 6 の、真ん中の時刻で横切る
verifyEqual(testCase, [E.tStart E.tEnd E.duration], [1.5 2.5 1])
verifyEqual(testCase, [E.extreme E.tExtreme E.nPoints], [2 2 1])
verifyFalse(testCase, E.cutAtStart || E.cutAtEnd)
end

function testAboveIsMirrored(testCase)
y = [0 3 9 4 0 0 7 0];
A = findEvents(1:8, y, 5, Side="above");
B = findEvents(1:8, -y, -5, Side="below");
verifyEqual(testCase, A.tStart, B.tStart)
verifyEqual(testCase, A.duration, B.duration)
verifyEqual(testCase, A.extreme, [9; 7])
end

function testHysteresisMerges(testCase)
y = [5 1 2.4 1 5 5 1 5];                          % 2.4 は、しきい値 2 を少しだけこえた点
verifyEqual(testCase, height(findEvents(1:8, y, 2)), 3)
E = findEvents(1:8, y, 2, Hysteresis=0.5);
verifyEqual(testCase, height(E), 2)
verifyEqual(testCase, E.nPoints, [3; 1])
end

function testHysteresisDoesNotStretchEnd(testCase)
% 戻り幅の間にいる点（2.3）は、区間の長さに入れない
E = findEvents(1:5, [5 1 2.3 2.3 5], 2, Hysteresis=0.5);
verifyEqual(testCase, E.tEnd, 2 + 1/1.3, AbsTol=1e-12)
end

function testMinDurationKeepsCutEvents(testCase)
y = [1 5 5 1 5 5 1];                              % 始めと終わりで切れた区間と、真ん中の短い区間
E = findEvents(1:7, y, 2, MinDuration=3);
verifyEqual(testCase, E.tRecorded, [1; 7])
verifyEqual(testCase, [E.cutAtStart E.cutAtEnd], [true false; false true])
end

function testBathData(testCase)
% 別の計算（Python）で数えた答えとくらべる
T = readtable(fullfile(testCase.TestData.root, "bath.csv"));
verifyEqual(testCase, height(findEvents(T.time, T.temp, 38)), 8)
E = findEvents(T.time, T.temp, 38, Hysteresis=0.5, MinDuration=1);
verifyEqual(testCase, height(E), 3)
id = eventNumber(T.time, E);
verifyEqual(testCase, min(T.temp(id == 1)), E.extreme(1))
end

% ---- まちがった入力 ----
function testTimeOrder(testCase)
verifyError(testCase, @() findEvents([0 2 1], [1 2 3], 2), "findEvents:timeOrder")
end

function testSizeMismatch(testCase)
verifyError(testCase, @() findEvents(1:3, 1:4, 2), "findEvents:sizeMismatch")
end

function testMissingValueStops(testCase)
verifyError(testCase, @() findEvents(1:3, [1 NaN 3], 2), "MATLAB:validators:mustBeFinite")
end
