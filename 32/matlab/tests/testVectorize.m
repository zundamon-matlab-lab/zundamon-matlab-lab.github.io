function tests = testVectorize
%TESTVECTORIZE 関数が正しく動くかを確かめる自動テスト
%   このフォルダーの 1 つ上（main.m のある所）で runtests("tests") と打つ。
%
% ずんだもんmatlab研究室 32本目「for を使わずにまとめて計算」（説明用の例）
tests = functiontests(localfunctions);
end

function setupOnce(testCase)
root = fileparts(fileparts(mfilename("fullpath")));
testCase.applyFixture(matlab.unittest.fixtures.PathFixture(root));
testCase.TestData.V = [5.0 4.8 5.1 4.9 5.2];
testCase.TestData.I = [0.10 0.12 0.09 0.11 0.10];
end

% ---- 動画の数 ----
function testVideoNumbers(testCase)
[P, S] = measuredPower(testCase.TestData.V, testCase.TestData.I);
verifyEqual(testCase, P, [0.5000; 0.5760; 0.4590; 0.5390; 0.5200], AbsTol=1e-12)
verifyEqual(testCase, [S.total S.mean S.max], [2.5940 0.5188 0.5760], AbsTol=1e-12)
verifyEqual(testCase, [S.nOver S.rateOver], [3 0.6])
end

function testShapeDoesNotMatter(testCase)
% 横と縦がまじっても、5×5 の表にならず、5 つの答えになる
V = testCase.TestData.V;
I = testCase.TestData.I;
verifySize(testCase, V.*I', [5 5])
verifyEqual(testCase, measuredPower(V, I'), measuredPower(V, I))
end

function testSizeMismatch(testCase)
verifyError(testCase, @() measuredPower(1:5, 1:4), "measuredPower:sizeMismatch")
end

% ---- 書き方をくらべる ----
function testAllVariantsAgree(testCase)
for task = vectorizationTasks()
    data = task.prepare(500);
    answer = task.variants{end}(data{:});
    for v = 1:numel(task.variants)
        verifyEqual(testCase, task.variants{v}(data{:}), answer, AbsTol=1e-12)
    end
end
end

function testKnownAnswers(testCase)
tasks = vectorizationTasks();
clip = tasks(2).variants;
average = tasks(3).variants;
for v = 1:3
    verifyEqual(testCase, clip{v}([1.2; -0.3; 0.8; -1.1; 0.5]), [1.2; 0; 0.8; 0; 0.5])
    verifyEqual(testCase, average{v}((1:7)'), [3; 4; 5], AbsTol=1e-12)
end
end

function testSpeedTable(testCase)
tasks = vectorizationTasks();
T = compareSpeed(tasks(1), [20000 40000]);      % 小さすぎると、速すぎて測れないという警告が出る
verifyEqual(testCase, height(T), 6)
verifyGreaterThan(testCase, T.seconds, 0)
verifyEqual(testCase, min(T.ratio(1:3)), 1)
end

function testWrongAnswerIsFound(testCase)
% 点を付け忘れて行列の計算になった書き方は、速さを測る前に止まる
bad.name = "わざとまちがえた例";
bad.prepare = @(n) {rand(n, 1), rand(n, 1)};
bad.labels = ["V'*I" "V.*I"];
bad.variants = {@(V, I) V'*I, @(V, I) V.*I};
verifyError(testCase, @() compareSpeed(bad, 10), "compareSpeed:differentAnswer")
end

% ---- 小分けの集計 ----
function testChunksMatchWhole(testCase)
stream = RandStream("twister", Seed=1);
x = 3 + randn(stream, 1003, 1);
for chunk = [1 7 100 5000]
    S = summarizeInChunks(@(i) x(i), numel(x), chunk);
    verifyEqual(testCase, S.n, numel(x))
    verifyEqual(testCase, [S.total S.mean S.std S.min S.max], ...
        [sum(x) mean(x) std(x) min(x) max(x)], RelTol=1e-12)
end
end

function testChunkReaderIsChecked(testCase)
verifyError(testCase, @() summarizeInChunks(@(~) 1, 10, 5), "summarizeInChunks:size")
end

function testFromMatFile(testCase)
% 説明に書いた使い方：MAT ファイルから少しずつ読む
folder = testCase.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture).Folder;
file = fullfile(folder, "big.mat");
V = 5 + 0.1*sin((1:1000)');
I = 0.1 + 0.01*cos((1:1000)');
save(file, "V", "I", "-v7.3")
m = matfile(file);
S = summarizeInChunks(@(i) m.V(i, 1).*m.I(i, 1), size(m, "V", 1), 300);
verifyEqual(testCase, [S.n S.mean S.std], [1000 mean(V.*I) std(V.*I)], RelTol=1e-12)
end
