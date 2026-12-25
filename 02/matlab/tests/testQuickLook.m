function tests = testQuickLook
%TESTQUICKLOOK 関数が正しく動くかを確かめる自動テスト
%   このフォルダーの 1 つ上（main.m のある所）で runtests("tests") と打つ。
%
% ずんだもんmatlab研究室 2本目「MATLABを動かしてみる」（説明用の例）
tests = functiontests(localfunctions);
end

function setupOnce(testCase)
root = fileparts(fileparts(mfilename("fullpath")));
testCase.applyFixture(matlab.unittest.fixtures.PathFixture(root));
end

% ---- 動画に出した数 ----
function testVideoProducts(testCase)
A = [1 2; 3 4];
B = [5 6; 7 8];
[text, value] = explainProduct(A, B, 1, 1);
verifyEqual(testCase, text, "1×5 + 2×7 = 19")
verifyEqual(testCase, value, 19)
C = zeros(2);
for k = 1:4
    [row, column] = ind2sub([2 2], k);
    [~, C(k)] = explainProduct(A, B, row, column);
end
verifyEqual(testCase, C, [19 22; 43 50])
verifyEqual(testCase, A .* B, [5 12; 21 32])
end

function testVideoNumberOfPoints(testCase)
R = stepError(@sin, [0 2*pi], [0.1 0.5]);
verifyEqual(testCase, R.points, [63; 13])
end

% ---- 貼り付けた文字を読む ----
function testFullWidthAndBlank(testCase)
D = parsePasted(["１．５　２"; "-  −3"]);        % 全角の数字・空白、見た目の似たマイナス
verifyEqual(testCase, D.X, [1.5 2; NaN -3])
verifyEmpty(testCase, D.skipped)
end

function testHeaderAndUnit(testCase)
D = parsePasted("電圧 [V]" + sprintf("\t") + "メモ番号" + newline + "5.0" + sprintf("\t") + "1,200");
verifyEqual(testCase, D.names, ["電圧" "メモ番号"])
verifyEqual(testCase, D.units, ["V" ""])
verifyEqual(testCase, D.X, [5 1200])
end

function testNotNumberIsReported(testCase)
D = verifyWarning(testCase, @() parsePasted(["1, 2"; "3, 4V"; "5, 6i"]), "parsePasted:notNumber");
verifyEqual(testCase, D.X, [1 2; 3 NaN; 5 NaN])
verifyEqual(testCase, D.skipped.text, ["4V"; "6i"])
verifyEqual(testCase, D.skipped.row, [2; 3])
end

function testRaggedRows(testCase)
verifyError(testCase, @() parsePasted(["1 2 3"; "4 5"]), "parsePasted:raggedRows")
verifyError(testCase, @() parsePasted("  "), "parsePasted:empty")
end

% ---- 集計 ----
function testSummaryByHand(testCase)
S = quickLook([1 2 3 4 NaN]);                     % 横並びでも 1 つの量とみなす
verifyEqual(testCase, [S.count S.missing], [4 1])
verifyEqual(testCase, [S.mean S.median S.min S.max], [2.5 2.5 1 4])
verifyEqual(testCase, S.std, sqrt(5/3), AbsTol=1e-12)
verifyEqual(testCase, S.se, sqrt(5/3)/2, AbsTol=1e-12)
end

function testOnlyOneValue(testCase)
S = quickLook([7; NaN]);
verifyEqual(testCase, S.mean, 7)
verifyTrue(testCase, isnan(S.std) && isnan(S.se))
end

function testBadInput(testCase)
verifyError(testCase, @() quickLook([NaN NaN]), "quickLook:noData")
verifyError(testCase, @() quickLook([1 Inf]), "quickLook:infinite")
verifyError(testCase, @() quickLook([1 2; 3 4], "a"), "quickLook:nameCount")
verifyError(testCase, @() explainProduct([1 2 3], [1 2 3], 1, 1), "explainProduct:innerSize")
verifyError(testCase, @() explainProduct(1, 1, 2, 1), "explainProduct:outOfRange")
end

function testNegativeInExplanation(testCase)
verifyEqual(testCase, explainProduct([-1 2], [3; -4], 1, 1), "(-1)×3 + 2×(-4) = -11")
end

% ---- 刻みとずれ（なめらかな曲線では、最大のずれは およそ 刻み^2/8 × 曲がり具合） ----
function testStepErrorMatchesTheory(testCase)
steps = [0.1; 0.05];
R = stepError(@sin, [0 2*pi], steps);
verifyEqual(testCase, R.maxError, steps.^2/8, RelTol=0.02)
end

function testPlotHasTwoPanelsPerQuantity(testCase)
X = [1 10; 2 NaN; 3 30];
fig = plotQuickLook(X, quickLook(X));
testCase.addTeardown(@() close(fig))
verifyEqual(testCase, numel(findobj(fig, "Type", "axes")), 4)
end

function testHistogramEdgesAreBetweenValues(testCase)
v = [5.01 4.99 5.02 5.00 4.98 5.01 5.03 5.00 4.99 5.01];   % 4.98〜4.99・5.00〜5.01・5.02〜5.03 の 3 箱
fig = plotQuickLook(v, quickLook(v));
testCase.addTeardown(@() close(fig))
verifyEqual(testCase, findobj(fig, "Type", "histogram").Values, [3 5 2])
end
