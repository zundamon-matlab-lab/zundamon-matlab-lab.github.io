function tests = testField
%TESTFIELD 関数が正しく動くかを確かめる自動テスト
%   このフォルダーの 1 つ上（main.m のある所）で runtests("tests") と打つ。
%
% ずんだもんmatlab研究室 21本目「2次元のデータをグラフに」（説明用の例）
tests = functiontests(localfunctions);
end

function setupOnce(testCase)
root = fileparts(fileparts(mfilename("fullpath")));
testCase.applyFixture(matlab.unittest.fixtures.PathFixture(root));
testCase.TestData.root = root;
[X, Y] = meshgrid(0:0.01:1, 0:0.01:0.6);                       % 動画の板と式
testCase.TestData.X = X;
testCase.TestData.Y = Y;
testCase.TestData.V = 20 + 60*exp(-((X - 0.4).^2 + (Y - 0.3).^2)/0.02);
end

% ---- 動画の数 ----
function testVideoNumbers(testCase)
V = testCase.TestData.V;
verifyEqual(testCase, nnz(V >= 50), 437)
[top, i] = max(V(:));
verifyEqual(testCase, [top testCase.TestData.X(i) testCase.TestData.Y(i)], [80 0.4 0.3], AbsTol=1e-12)
end

function testAreaOfCircle(testCase)
% この式で 50 ℃以上になるのは円の中。面積は pi*0.02*log(2) と手で計算できる
A = areaAbove(testCase.TestData.X, testCase.TestData.Y, testCase.TestData.V, 50);
verifyEqual(testCase, A.area, pi*0.02*log(2), RelTol=0.005)
verifyEqual(testCase, A.known, 0.6, AbsTol=1e-12)
end

% ---- 平らな面なら、答えがぴったりわかる ----
function testAreaOfRamp(testCase)
[X, Y] = meshgrid(0:0.25:1);
A = areaAbove(X, Y, X, 0.3);
verifyEqual(testCase, A.area, 0.7, AbsTol=1e-12)
end

function testAreaSkipsNaN(testCase)
[X, Y] = meshgrid(0:2);
V = ones(3);
V(1, 1) = NaN;                                 % 角が NaN の三角形だけ、わからない範囲になる
A = areaAbove(X, Y, V, 0);
verifyEqual(testCase, [A.known A.fraction], [3.5 1], AbsTol=1e-12)
end

function testGridRecoversPlane(testCase)
P = [0 0; 1 0; 0 1; 1 1; 0.3 0.6; 0.7 0.2];
for m = ["natural" "linear"]
    [X, Y, V] = gridScattered(P(:, 1), P(:, 2), 1 + 2*P(:, 1) + 3*P(:, 2), 0:0.5:1, 0:0.5:1, Method=m);
    verifyEqual(testCase, V, 1 + 2*X + 3*Y, AbsTol=1e-9)
end
end

function testOutsideIsNaN(testCase)
[~, ~, V] = gridScattered([0; 1; 0], [0; 0; 1], [1; 2; 3], [0.2 0.9], [0.2 0.9]);
verifyEqual(testCase, isnan(V), [false false; false true] | [false true; true true])
end

function testSliceOfPlane(testCase)
[X, Y] = meshgrid(0:0.1:4, 0:0.1:3);
[d, v] = sliceField(X, Y, X + Y, [0 0], [4 3], 11);
verifyEqual(testCase, d(end), 5, AbsTol=1e-12)
verifyEqual(testCase, v, d*7/5, AbsTol=1e-9)
end

function testLeaveOneOutOnPlane(testCase)
[X, Y] = meshgrid(0:3);
e = leaveOneOut(X(:), Y(:), 2*X(:) - Y(:));
inside = X(:) > 0 & X(:) < 3 & Y(:) > 0 & Y(:) < 3;
verifyEqual(testCase, e(inside), zeros(4, 1), AbsTol=1e-9)
end

% ---- 気をつける入力 ----
function testRepeatedPoint(testCase)
[~, ~, V] = verifyWarning(testCase, ...
    @() gridScattered([0; 1; 0; 0], [0; 0; 1; 1], [0; 0; 2; 4], 0, 1), "gridScattered:repeatedPoint");
verifyEqual(testCase, V, 3, AbsTol=1e-9)
end

function testPointsOnOneLine(testCase)
verifyError(testCase, @() gridScattered([0; 1; 2], [0; 1; 2], [1; 2; 3], 0:2, 0:2), "gridScattered:onOneLine")
end

function testMeasuredPlate(testCase)
% 測った点だけから作った面でも、熱い範囲の面積は、式の答えの 15 % 以内
D = readtable(fullfile(testCase.TestData.root, "plate_points.csv"));
[X, Y, V] = gridScattered(D.x, D.y, D.temp, 0:0.01:1, 0:0.01:0.6);
A = areaAbove(X, Y, V, 50);
verifyEqual(testCase, A.area, pi*0.02*log(2), RelTol=0.15)
end
