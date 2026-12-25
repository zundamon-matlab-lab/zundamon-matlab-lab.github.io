function result = solveCircuit(parts)
%SOLVECIRCUIT 部品の表から、各点の電圧と、各部品の電流・電力を求める（節点解析）
%   parts は、次の列をもつ表（readtable で CSV から読める）。1 行が部品 1 つ。
%     name   部品の名前（R1 など。同じ名前は使えない）
%     type   "R" 抵抗、"V" 電圧源、"I" 電流源
%     from   つなぐ点の名前。"0" か "GND" が 0 V の基準
%     to     もう片方の点の名前
%     value  値。抵抗は [Ω]、電圧源は [V]（from が to より高い）、
%            電流源は [A]（部品の中を from から to へ流れる）
%
%   result は構造体：
%     nodes  点の名前と電圧 [V]（基準の点から見た値）
%     parts  部品の電圧 [V]・電流 [A]（from から to の向きが正）・
%            電力 [W]（正：使っている、負：送り出している）
%     A, b   解いた連立方程式 A*x = b（x は、点の電圧と、電圧源の電流）
%     info   残差・条件数（solveLinearSystem）
%     powerBalance  電力の合計 [W]。0 に近いはず
%
%   式の立て方：どの点でも、出ていく電流の合計は 0（キルヒホッフの電流の法則）。
%   抵抗の電流は（両はしの電圧の差）÷ 抵抗。電圧源の電流はわからないので、未知数に加える。
%
% ずんだもんmatlab研究室 13本目「連立方程式を行列で解く」（説明用の例）
arguments
    parts table
end

parts = checkCircuit(parts);
nodes = setdiff(unique([parts.from; parts.to], "stable"), "0", "stable");
nNode = numel(nodes);
nPart = height(parts);

% つなぎ方の行列 C：点（行）から出ていく部品（列）が +1、入ってくる部品が -1
C = (nodes == parts.from') - (nodes == parts.to');
isR = parts.type == "R";
isV = parts.type == "V";
isI = parts.type == "I";
G = diag(1./parts.value(isR));            % 電流の流れやすさ（抵抗の逆数）

A = [C(:, isR)*G*C(:, isR)'  C(:, isV);
     C(:, isV)'              zeros(nnz(isV))];
b = [-C(:, isI)*parts.value(isI); parts.value(isV)];
[x, info] = solveLinearSystem(A, b);

nodeVoltage = x(1:nNode);
voltage = C'*nodeVoltage;                 % from の電圧 − to の電圧
current = zeros(nPart, 1);
current(isR) = voltage(isR)./parts.value(isR);
current(isV) = x(nNode+1:end);
current(isI) = parts.value(isI);
power = voltage.*current;

result.nodes = table(nodes, nodeVoltage, VariableNames=["node" "voltage_V"]);
result.parts = [parts table(voltage, current, power, ...
    VariableNames=["voltage_V" "current_A" "power_W"])];
result.A = A;
result.b = b;
result.info = info;
result.powerBalance = sum(power);
end
