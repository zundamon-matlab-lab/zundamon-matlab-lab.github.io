function tests = testIntervals
%TESTINTERVALS 関数が正しく動くかを確かめる自動テスト
%   このフォルダーの 1 つ上（main.m のある所）で runtests("tests") と打つ。
%
% ずんだもんmatlab研究室 33本目「mod と floor で時刻を分ける」（説明用の例）
tests = functiontests(localfunctions);
end

function setupOnce(testCase)
root = fileparts(fileparts(mfilename("fullpath")));
testCase.applyFixture(matlab.unittest.fixtures.PathFixture(root));
testCase.TestData.root = root;
end

% ---- 動画の数 ----
function testVideoFormat(testCase)
verifyEqual(testCase, formatElapsed(seconds([45 90 135 200])), ["0分45秒" "1分30秒" "2分15秒" "3分20秒"])
verifyEqual(testCase, formatElapsed(seconds(3725)), "1時間02分05秒")
verifyEqual(testCase, formatElapsed(seconds(-75)), "-1分15秒")
verifyEqual(testCase, formatElapsed(seconds([135.7 59.96]), Decimals=1), ["2分15.7秒" "1分00.0秒"])
end

function testVideoMinuteMean(testCase)
t = 0:179;
S = summarizeByInterval(seconds(t), 20 + 0.1*t, minutes(1));
verifyEqual(testCase, S.average, [22.95; 28.95; 34.95], AbsTol=1e-10)
verifyEqual(testCase, S.n, [60; 60; 60])
end

function testVideoMissingMinute(testCase)
t = [0:59 120:179];                              % 60〜119 秒の記録がない
S = summarizeByInterval(seconds(t), 20 + 0.1*t, minutes(1));
verifyEqual(testCase, S.average, [22.95; NaN; 34.95], AbsTol=1e-10)
verifyEqual(testCase, S.n, [60; 0; 60])
verifyEqual(testCase, S.coverage, [1; 0; 1])
end

function testVideoPick(testCase)
verifyEqual(testCase, pickEvery(seconds(0:59), seconds(10))' - 1, 0:10:50)
t = 3:62;                                        % 3 秒から始まる記録を、始めから 10 秒ごとに
idx = pickEvery(seconds(t), seconds(10), Origin="first");
verifyEqual(testCase, t(idx), 3:10:53)
end

% ---- 小数の時刻・区切りの端 ----
function testDecimalBoundary(testCase)
% 0.1 秒ごとの記録を 0.1 秒の幅で分けると、どの区切りにもちょうど 1 個ずつ入る
t = seconds((0:20)*0.1);
S = summarizeByInterval(t, 0:20, seconds(0.1));
verifyEqual(testCase, S.n, ones(21, 1))
end

function testEdgeGoesToNext(testCase)
S = summarizeByInterval(seconds([0 59.999 60]), [1 2 3], minutes(1));
verifyEqual(testCase, S.n, [2; 1])
end

function testPickWithJitter(testCase)
t = [0 4.99 9.98 10.4 15.02 20.01 24.99];
verifyEqual(testCase, t(pickEvery(seconds(t), seconds(10))), [0 9.98 20.01])
end

% ---- 日付をまたぐ記録 ----
function testAcrossMidnight(testCase)
t = datetime(2026, 11, 20, 23, 59, 30) + seconds(0:59);
S = summarizeByInterval(t, ones(1, 60), minutes(1));
verifyEqual(testCase, S.n, [30; 30])
verifyEqual(testCase, S.from, datetime(2026, 11, 20, 23, 59, 0) + minutes([0; 1]))
end

function testSameAsRetime(testCase)
% MATLAB の retime（timetable を決まった間隔にまとめる関数）と同じ平均になる
opts = detectImportOptions(fullfile(testCase.TestData.root, "logger.csv"));
opts = setvartype(opts, "time", "datetime");
opts = setvaropts(opts, "time", InputFormat="yyyy-MM-dd HH:mm:ss.SSS");
T = readtable(fullfile(testCase.TestData.root, "logger.csv"), opts);
S = summarizeByInterval(T.time, T.temp, minutes(1));
R = retime(table2timetable(T), "minutely", "mean");
verifyEqual(testCase, S.average, R.temp, AbsTol=1e-10)
verifyEqual(testCase, S.n(S.n == 0), 0)          % 記録が 1 つもない 1 分が、ちょうど 1 つある
end

% ---- まちがった入力 ----
function testBadWidth(testCase)
verifyError(testCase, @() summarizeByInterval(seconds(0:3), 0:3, seconds(0)), "toMilliseconds:badWidth")
end

function testNumericTime(testCase)
% 数のまま渡すと、秒なのか分なのかがわからないので、受け取らない
verifyError(testCase, @() summarizeByInterval(0:3, 0:3, seconds(1)), "MATLAB:validators:mustBeA")
end
