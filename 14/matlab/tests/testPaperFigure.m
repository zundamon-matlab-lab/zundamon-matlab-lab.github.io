function tests = testPaperFigure
%TESTPAPERFIGURE 関数が正しく動くかを確かめる自動テスト
%   このフォルダーの 1 つ上（main.m のある所）で runtests("tests") と打つ。
%
% ずんだもんmatlab研究室 14本目「論文・発表に使えるグラフ」（説明用の例）
tests = functiontests(localfunctions);
end

function setupOnce(testCase)
root = fileparts(fileparts(mfilename("fullpath")));
testCase.applyFixture(matlab.unittest.fixtures.PathFixture(root));
end

function setup(testCase)
f = testCase.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture);
testCase.TestData.base = fullfile(f.Folder, "fig");
testCase.TestData.style = paperStyle(WidthMm=85, HeightMm=60);
testCase.TestData.fig = newPaperFigure(testCase.TestData.style);
testCase.addTeardown(@() close(testCase.TestData.fig))
end

function testSavedSize(testCase)
% 85 × 60 mm と決めたら、できたファイルも 85 × 60 mm になる
ax = axes(testCase.TestData.fig);
paperPlot(ax, 0:10, (0:10).^2, 1, testCase.TestData.style);
r = exportPaperFigure(testCase.TestData.fig, testCase.TestData.base, ...
    Formats=["pdf" "png" "tif"], Resolution=300);
verifyEqual(testCase, r.widthMm, [85; 85; 85], AbsTol=0.6)
verifyEqual(testCase, r.heightMm, [60; 60; 60], AbsTol=0.6)
verifyTrue(testCase, all(isfile(r.file)))
end

function testFontSize(testCase)
% main と同じく、描き終わってから fontsize でそろえると、軸・軸の名前・凡例が全部同じ大きさになり、
% 保存した図の字も、頼んだ 8 ポイントより小さくならない
style = testCase.TestData.style;
ax = axes(testCase.TestData.fig);
paperPlot(ax, 1:3, 1:3, 1, style, Name="a");
xlabel(ax, "x")
lg = legend(ax);
drawnow
fontsize(testCase.TestData.fig, style.FontSize, "points")
drawnow
verifyEqual(testCase, [ax.FontSize ax.XLabel.FontSize lg.FontSize], style.FontSize*[1 1 1], AbsTol=1e-6)
r = exportPaperFigure(testCase.TestData.fig, testCase.TestData.base, Formats="png", Resolution=100);
verifyGreaterThanOrEqual(testCase, r.minFontPt, 8)
verifyLessThan(testCase, r.minFontPt, 9)
end

function testSmallFontWarning(testCase)
ax = axes(testCase.TestData.fig);
ax.FontSize = 4;
verifyWarning(testCase, @() exportPaperFigure(testCase.TestData.fig, testCase.TestData.base, ...
    Formats="png", Resolution=100), "exportPaperFigure:smallFont")
end

function testLinesDiffer(testCase)
% 続けて描いた線は、色・線の種類・印がどれもちがう
ax = axes(testCase.TestData.fig);
for k = 1:4
    h(k) = paperPlot(ax, 1:100, (1:100)*k, k, testCase.TestData.style); %#ok<AGROW>
end
verifyEqual(testCase, numel(ax.Children), 4)
verifyEqual(testCase, numel(unique(string({h.LineStyle}))), 4)
verifyEqual(testCase, numel(unique(string({h.Marker}))), 4)
verifyEqual(testCase, height(unique(vertcat(h.Color), "rows")), 4)
verifyLessThanOrEqual(testCase, numel(h(1).MarkerIndices), 10)
end

function testPanelLabels(testCase)
layout = tiledlayout(testCase.TestData.fig, 1, 2);
a = nexttile(layout);
b = nexttile(layout);
title(b, "電流")
addPanelLabels([a b])
verifyEqual(testCase, string(a.Title.String), "(a)")
verifyEqual(testCase, string(b.Title.String), "(b) 電流")
verifyEqual(testCase, string(a.TitleHorizontalAlignment), "left")
end

function testLabelCount(testCase)
ax = axes(testCase.TestData.fig);
verifyError(testCase, @() addPanelLabels(ax, ["(a)" "(b)"]), "addPanelLabels:count")
end

function testBadSize(testCase)
verifyError(testCase, @() paperStyle(WidthMm=-85), "MATLAB:validators:mustBePositive")
end

function testVideoErrorbarNumbers(testCase)
W = [9.2 10.9 10.1; 18.7 21.4 20.0; 28.6 31.8 29.9; 38.2 42.1 40.3; 47.9 52.6 50.1];
verifyEqual(testCase, mean(W, 2)', [10.067 20.033 30.100 40.200 50.200], AbsTol=5e-4)
verifyEqual(testCase, std(W, 0, 2)', [0.8505 1.3503 1.6093 1.9519 2.3516], AbsTol=5e-5)
end
