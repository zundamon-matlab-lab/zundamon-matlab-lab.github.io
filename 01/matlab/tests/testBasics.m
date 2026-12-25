function tests = testBasics
%TESTBASICS 関数が正しく動くかを確かめる自動テスト
%   このフォルダーの 1 つ上（main.m のある所）で runtests("tests") と打つ。
%
% ずんだもんmatlab研究室 1本目「MATLABってそもそも何？」（説明用の例）
tests = functiontests(localfunctions);
end

function setupOnce(testCase)
root = fileparts(fileparts(mfilename("fullpath")));
testCase.applyFixture(matlab.unittest.fixtures.PathFixture(root));
testCase.TestData.episodes = fullfile(root, "data", "episodes.csv");
end

% ---- 動画に出した数 ----
function testVideoNumbers(testCase)
A = [1 2; 3 4];
B = [5 6; 7 8];
verifyEqual(testCase, A * B, [19 22; 43 50])
verifyEqual(testCase, A .* B, [5 12; 21 32])
M = [1 2 3; 4 5 6; 7 8 9];
verifyEqual(testCase, [M(3,2) M(3,end)], [8 9])
verifyEqual(testCase, M(3,:), [7 8 9])
verifyEqual(testCase, numel(0:0.1:2*pi), 63)
end

% ---- 掛け算の判定が、本当に計算した結果と合うか ----
function testProductsAgreeWithRealCalculation(testCase)
sizes = {[2 2], [2 3], [3 2], [1 3], [3 1], [1 1], [4 2]};
for i = 1:numel(sizes)
    for j = 1:numel(sizes)
        A = ones(sizes{i});
        B = ones(sizes{j});
        R = whichProducts(A, B);
        calc = {@() A*B, @() A.'*B, @() A*B.', @() A.*B, @() A.*B.'};
        for k = 1:numel(calc)
            try
                actual = join(string(size(calc{k}())), "×");
            catch
                actual = "";
            end
            verifyEqual(testCase, R.resultSize(k), actual)
            verifyEqual(testCase, R.possible(k), actual ~= "")
        end
    end
end
end

function testExpansionIsNoted(testCase)
R = whichProducts([1 2 3], [1; 2; 3]);
row = R(R.expression == "A .* B", :);
verifyEqual(testCase, row.resultSize, "3×3")
verifySubstring(testCase, row.note, "広げて")
end

% ---- 場所を探す ----
function testLocateMaxAndTies(testCase)
R = locateValue([1 9; 9 2], "max");
verifyEqual(testCase, R{:, :}, [1 2 9; 2 1 9])
end

function testLocateNearestAndMissing(testCase)
R = locateValue([1 2 NaN; 4 5 6], 5.2);
verifyEqual(testCase, R{:, :}, [2 2 5])
R = locateValue([1 2 NaN; 4 5 6], "min");
verifyEqual(testCase, R{:, :}, [1 1 1])
end

function testLocateBadInput(testCase)
verifyError(testCase, @() locateValue([1 2], "big"), "locateValue:badTarget")
verifyError(testCase, @() locateValue([NaN NaN], "max"), "locateValue:allMissing")
end

% ---- 環境と回の一覧 ----
function testEnvironmentHasMatlab(testCase)
[info, products] = checkEnvironment();
verifyTrue(testCase, any(products.name == "MATLAB"))
verifyTrue(testCase, startsWith(info.release, "R20"))
end

function testEpisodesWithMatlabOnly(testCase)
E = checkEpisodes(testCase.TestData.episodes, "MATLAB");
verifyEqual(testCase, E.episode, (1:40).')
verifyEqual(testCase, E.episode(~E.ok), [4; 35; 36; 37; 39])
verifySubstring(testCase, E.status(4), "Simulink")
verifySubstring(testCase, E.status(39), "一部だけ")
end

% ---- グラフ ----
function testPlotDrawsOneLinePerColumn(testCase)
x = (0:0.1:2*pi).';
fig = plotWaves(x, sin(x * [1 2 3]), "k = " + (1:3), WidthMm=85);
testCase.addTeardown(@() close(fig))
curves = findobj(fig, "Type", "line");
verifyEqual(testCase, numel(curves), 3)
verifyEqual(testCase, fig.Position(3), 8.5, AbsTol=0.1)
end

function testPlotRejectsWrongSizes(testCase)
verifyError(testCase, @() plotWaves(1:5, ones(4, 2), ["a" "b"]), "plotWaves:sizeMismatch")
verifyError(testCase, @() plotWaves(1:5, ones(5, 2), "a"), "plotWaves:nameCount")
end
