function files = newFunction(name, folder)
%NEWFUNCTION 新しい関数ファイルと、そのテストのひな型を作る
%   files = labtools.newFunction("myPeak", "results")
%   results/myPeak.m と results/tests/testmyPeak.m を作り、その場所を返す。
%   説明の書く所・入力の確かめ・テストの形が最初から入っているので、中身だけを書けばよい。
%   同じ名前のファイルがあるときは、上書きせずにエラーにする。
%   MATLAB にもうある名前（mean など）のときは、警告を出す。

%   ずんだもんmatlab研究室 20本目「関数ファイルを作る」（説明用の例）
arguments
    name (1,1) string
    folder (1,1) string {mustBeFolder}
end
if ~isvarname(name)
    error("labtools:badName", ...
        "「%s」は関数の名前に使えません。英字で始めて、英字・数字・_ だけにしてください。", name)
end
files = [fullfile(folder, name + ".m") fullfile(folder, "tests", "test" + name + ".m")];
if any(isfile(files))
    error("labtools:fileExists", "同じ名前のファイルがもうあります：%s", files(find(isfile(files), 1)))
end
found = which(name);
if ~isempty(found)
    warning("labtools:nameTaken", "「%s」は、もうある名前です（%s）。別の名前にするのが安全です。", name, found)
end

body = [
    "function y = NAME(x)"
    "%NAME ここに、何をする関数かを 1 行で書く"
    "%   y = NAME(x)"
    "%     x  測った値の並び"
    "%     y  計算した値"
    "%   例：NAME([1 2 3])"
    "arguments"
    "    x (:,1) double {mustBeNonempty, mustBeFinite}"
    "end"
    ""
    "y = mean(x);   % ここを、自分の計算に書きかえる"
    "end"];
test = [
    "function tests = testNAME"
    "tests = functiontests(localfunctions);"
    "end"
    ""
    "function setupOnce(testCase)"
    "root = fileparts(fileparts(mfilename(""fullpath"")));"
    "testCase.applyFixture(matlab.unittest.fixtures.PathFixture(root));"
    "end"
    ""
    "function testKnownAnswer(testCase)   % 手で計算できる例を書く"
    "verifyEqual(testCase, NAME([1 2 3]), 2, AbsTol=1e-12)"
    "end"];
if ~isfolder(fullfile(folder, "tests"))
    mkdir(fullfile(folder, "tests"))
end
writeText(files(1), replace(body, "NAME", name))
writeText(files(2), replace(test, "NAME", name))
end

function writeText(file, rows)
fid = fopen(file, "w", "n", "UTF-8");
if fid < 0
    error("labtools:cannotOpen", "%s に書けません。", file)
end
closeFile = onCleanup(@() fclose(fid));
fprintf(fid, "%s\n", rows);
end
