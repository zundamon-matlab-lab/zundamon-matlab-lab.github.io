function tests = testCircuit
%TESTCIRCUIT 関数が正しく動くかを確かめる自動テスト
%   このフォルダーの 1 つ上（main.m のある所）で runtests("tests") と打つ。
%
% ずんだもんmatlab研究室 13本目「連立方程式を行列で解く」（説明用の例）
tests = functiontests(localfunctions);
end

function setupOnce(testCase)
root = fileparts(fileparts(mfilename("fullpath")));
testCase.applyFixture(matlab.unittest.fixtures.PathFixture(root));
end

% ---- 動画の連立方程式 ----
function testVideoEquations(testCase)
verifyEqual(testCase, solveLinearSystem([1 1; 2 -1], [10; 2]), [4; 6], AbsTol=1e-12)
verifyEqual(testCase, solveLinearSystem([2 1 -1; -3 -1 2; -2 1 2], [8; -11; -3]), [2; 3; -1], AbsTol=1e-12)
X = solveLinearSystem([5 -3; -3 7], [10 20; -5 -5]);        % 2 つの条件をまとめて
verifyEqual(testCase, X, [55 125; 5 35]/26, AbsTol=1e-12)   % 手で解いた分数の答え
end

function testLeastSquaresMatchesPolyfit(testCase)
t = (0:4)';
y = [1.1; 2.9; 5.2; 6.8; 9.1];
[p, info] = solveLinearSystem([t ones(5, 1)], y);
verifyEqual(testCase, p', polyfit(t, y, 1), AbsTol=1e-12)
verifyEqual(testCase, p, [1.99; 1.04], AbsTol=1e-12)
verifyEqual(testCase, info.type, "leastSquares")
end

function testConditionNumber(testCase)
[x, info] = solveLinearSystem([1 2; 2 4.001], [3; 6.001]);
verifyEqual(testCase, x, [1; 1], AbsTol=1e-9)
verifyEqual(testCase, info.conditionNumber, 2.5008e4, RelTol=1e-4)
end

function testSingularIsExplained(testCase)
A = [1 2; 2 4];
verifyError(testCase, @() solveLinearSystem(A, [3; 6]), "solveLinearSystem:manySolutions")
verifyError(testCase, @() solveLinearSystem(A, [3; 7]), "solveLinearSystem:noSolution")
verifyError(testCase, @() solveLinearSystem(A, [3 6]), "solveLinearSystem:sizeMismatch")
end

% ---- 答えのわかる回路 ----
function testVideoCircuit(testCase)
r = solveCircuit(circuit("V1","V","A","0",10, "R1","R","A","M",2, "R3","R","M","0",3, ...
                         "R2","R","M","C",4, "V2","V","C","0",5));
I = r.parts.current_A;
verifyEqual(testCase, I([2 4 3]), [55; 5; 50]/26, AbsTol=1e-12)     % 2.1154、0.1923、1.9231 A
verifyEqual(testCase, r.powerBalance, 0, AbsTol=1e-12)
end

function testSeriesAndParallel(testCase)
% 2 Ω と（3 Ω と 6 Ω の並列 = 2 Ω）の直列に 12 V → 3 A
r = solveCircuit(circuit("E","V","P","gnd",12, "Ra","R","P","Q",2, "Rb","R","Q","GND",3, "Rc","R","Q","0",6));
verifyEqual(testCase, r.parts.current_A, [-3; 3; 2; 1], AbsTol=1e-12)
end

function testCubeOfResistors(testCase)
% 立方体の辺 12 本が全部 1 Ω のとき、向かい合う角の間の抵抗は 5/6 Ω
corner = dec2bin(0:7, 3) - '0';
rows = {};
for i = 1:8
    for j = i+1:8
        if sum(corner(i, :) ~= corner(j, :)) == 1
            rows = [rows {"R" + i + j, "R", string(i-1), string(j-1), 1}]; %#ok<AGROW>
        end
    end
end
rows = [rows {"I1", "I", "0", "7", 1}];                             % 1 A を点 7 へ送りこむ
r = solveCircuit(circuit(rows{:}));
verifyEqual(testCase, r.nodes.voltage_V(r.nodes.node == "7"), 5/6, AbsTol=1e-12)
end

function testSuperposition(testCase)
parts = circuit("V1","V","A","0",10, "R1","R","A","M",2, "R3","R","M","0",3, "R2","R","M","C",4, "V2","V","C","0",5);
both = solveCircuit(parts).parts.current_A;
left = parts;   left.value(5) = 0;                                  % 0 V の電圧源は、ただの線と同じ
right = parts;  right.value(1) = 0;
verifyEqual(testCase, solveCircuit(left).parts.current_A + solveCircuit(right).parts.current_A, both, AbsTol=1e-12)
end

function testSweep(testCase)
parts = circuit("V1","V","A","0",10, "R1","R","A","M",2, "R3","R","M","0",3, "R2","R","M","C",4, "V2","V","C","0",5);
S = sweepPart(parts, "V1", [10 20]);
verifyEqual(testCase, S.I_R1, [55; 125]/26, AbsTol=1e-12)           % 2.1154、4.8077 A
verifyEqual(testCase, S.I_R2, [5; 35]/26, AbsTol=1e-12)             % 0.1923、1.3462 A
verifyError(testCase, @() sweepPart(parts, "R9", 1), "sweepPart:noSuchPart")
end

% ---- 解けない回路・まちがった表 ----
function testFloatingNode(testCase)
bad = circuit("V1","V","A","0",5, "R1","R","A","0",10, "R2","R","X","Y",10);
verifyError(testCase, @() solveCircuit(bad), "checkCircuit:floatingNode")
onlySource = circuit("I1","I","0","A",1, "R1","R","B","0",10);      % A は電流源だけにつながる
verifyError(testCase, @() solveCircuit(onlySource), "checkCircuit:floatingNode")
end

function testVoltageLoop(testCase)
bad = circuit("V1","V","A","0",5, "V2","V","A","0",6, "R1","R","A","0",10);
verifyError(testCase, @() solveCircuit(bad), "checkCircuit:voltageLoop")
end

function testBadTables(testCase)
good = circuit("V1","V","A","0",5, "R1","R","A","0",10);
verifyError(testCase, @() solveCircuit(removevars(good, "value")), "checkCircuit:missingColumn")
t = good;  t.value(2) = -10;
verifyError(testCase, @() solveCircuit(t), "checkCircuit:badValue")
t = good;  t.type(2) = "C";
verifyError(testCase, @() solveCircuit(t), "checkCircuit:unknownType")
t = good;  t.name(2) = "V1";
verifyError(testCase, @() solveCircuit(t), "checkCircuit:duplicateName")
t = good;  t.from = ["A"; "A"];  t.to = ["B"; "B"];
verifyError(testCase, @() solveCircuit(t), "checkCircuit:noGround")
end

function parts = circuit(varargin)
% 名前・種類・点・点・値 を並べて、部品の表を作る
c = reshape(varargin, 5, [])';
parts = table(string(c(:, 1)), string(c(:, 2)), string(c(:, 3)), string(c(:, 4)), cell2mat(c(:, 5)), ...
    VariableNames=["name" "type" "from" "to" "value"]);
end
