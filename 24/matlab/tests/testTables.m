function tests = testTables
%TESTTABLES 関数が正しく動くかを確かめる自動テスト
%   このフォルダーの 1 つ上（main.m のある所）で runtests("tests") と打つ。
%
% ずんだもんmatlab研究室 24本目「fprintf と sprintf」（説明用の例）
tests = functiontests(localfunctions);
end

function setupOnce(testCase)
root = fileparts(fileparts(mfilename("fullpath")));
testCase.applyFixture(matlab.unittest.fixtures.PathFixture(root));
end

% ---- 動画に出した表示 ----
function testVideoFormats(testCase)
verifyEqual(testCase, sprintf("%-4s %7.2f %3d", "A", 10.17, 3), "A      10.17   3")
verifyEqual(testCase, sprintf("[%8.2f][%-8.2f]", 25.4567, 25.4567), "[   25.46][25.46   ]")
verifyEqual(testCase, sprintf("%.3e", 0.000123), "1.230e-04")
verifyEqual(testCase, sprintf("%d: %.2f|", [1 2 3; 10.17 12.25 11.08]), "1: 10.17|2: 12.25|3: 11.08|")
verifyEqual(testCase, sprintf("sample_%02d.csv", 3), "sample_03.csv")
end

function testVideoFileNames(testCase)
verifyEqual(testCase, numberedNames(["A" "B" "C"]), ["res_01_A.csv" "res_02_B.csv" "res_03_C.csv"])
end

% ---- 不確かさに合わせた丸め ----
function testRoundingByHand(testCase)
[v, e] = formatUncertain([10.1667 12.25 11.08], [0.2028 0.1555 0.0860]);
verifyEqual(testCase, v, ["10.17" "12.25" "11.080"])
verifyEqual(testCase, e, ["0.20" "0.16" "0.086"])
[v, e] = formatUncertain(12345, 678);               % 10 の位まで
verifyEqual(testCase, [v e], ["12350" "680"])
[v, e] = formatUncertain(10.1667, 0.2028, Digits=1);
verifyEqual(testCase, [v e], ["10.2" "0.2"])
end

function testRoundingThatAddsDigit(testCase)
[v, e] = formatUncertain([1.23456 5], [0.0996 9.97]);
verifyEqual(testCase, v, ["1.23" "5"])
verifyEqual(testCase, e, ["0.10" "10"])
end

function testNoUncertainty(testCase)
[v, e] = formatUncertain([3.14159 NaN], [NaN 0.1]);
verifyEqual(testCase, v, ["3.142" "—"])
verifyEqual(testCase, e, ["—" "—"])
verifyEqual(testCase, formatUncertain(-0.001, 0.1), "0.00")     % 「-0.00」にしない
end

% ---- 表の形 ----
function testCellsFromTable(testCase)
T = table(["a"; "b"], [1.234; 5.678], [0.1; 0.2], [3; 4], VariableNames=["name" "x" "dx" "n"]);
T.Properties.VariableUnits = ["" "V" "V" ""];
[cells, align] = tableToCells(T, Uncertain=["x" "dx"]);
verifyEqual(testCase, cells, ["name" "x ± dx [V]" "n"; "a" "1.23 ± 0.10" "3"; "b" "5.68 ± 0.20" "4"])
verifyEqual(testCase, align, ["l" "r" "r"])
end

function testTextIsAligned(testCase)
text = writeResultTable(["試料" "n"; "A" "10"; "長い名前" "5"], Align=["l" "r"]);
rows = splitlines(text);
verifyEqual(testCase, rows(1), "試料       n")       % 全角は 2 文字ぶん
verifyEqual(testCase, rows(3), "A         10")
verifyEqual(testCase, rows(4), "長い名前   5")
end

function testSpecialCharacters(testCase)
c = ["a,b" "x_1"; "5%" "a|b"];
verifyEqual(testCase, splitlines(writeResultTable(c, Format="csv")), ["""a,b"",x_1"; "5%,a|b"])
verifySubstring(testCase, writeResultTable(c, Format="markdown"), "a\|b")
tex = writeResultTable(c, Format="latex");
verifySubstring(testCase, tex, "x\_1")
verifySubstring(testCase, tex, "5\%")
end

function testSavedFileIsSameText(testCase)
f = testCase.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture);
file = fullfile(f.Folder, "t.tex");
text = writeResultTable(["平均 [℃]" "100%"; "1" "2"], Format="latex", File=file, Caption="題", Label="t");
verifyEqual(testCase, string(strip(fileread(file, Encoding="UTF-8"))), text)
end

function testNamesAreSafeAndSorted(testCase)
names = numberedNames("run " + (1:120), Prefix="a", Extension=".txt");
verifyEqual(testCase, names(1), "a_001_run-1.txt")
verifyEqual(testCase, sort(names), names)            % 名前の順＝番号の順
verifyEqual(testCase, numberedNames("25℃/1:a"), "res_01_25℃-1-a.csv")
end

function testBadInput(testCase)
verifyError(testCase, @() formatUncertain([1 2], 0.1), "formatUncertain:sizeMismatch")
verifyError(testCase, @() formatUncertain(1, -0.1), "formatUncertain:negative")
verifyError(testCase, @() tableToCells(table(1), Uncertain=["x" "dx"]), "tableToCells:missingColumn")
verifyError(testCase, @() writeResultTable(["a" "b"], Align="l"), "writeResultTable:alignCount")
end
