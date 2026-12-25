function S = sweepPart(parts, name, values)
%SWEEPPART 1 つの部品の値だけを変えて、そのたびに回路を解く
%   S = sweepPart(parts, "V1", 0:20) は、1 行が 1 つの条件の表を返す。
%   列は、変えた値（value）、点の電圧（V_点の名前）、部品の電流（I_部品の名前）。
%
% ずんだもんmatlab研究室 13本目「連立方程式を行列で解く」（説明用の例）
arguments
    parts table
    name (1,1) string
    values (:,1) double {mustBeNonempty, mustBeFinite}
end

k = find(string(parts.name) == name);
if isempty(k)
    error("sweepPart:noSuchPart", "%s という部品は、表にありません。", name)
end
for i = numel(values):-1:1                % うしろから入れると、入れ物の大きさが最初に決まる
    parts.value(k) = values(i);
    r = solveCircuit(parts);
    V(i, :) = r.nodes.voltage_V';
    I(i, :) = r.parts.current_A';
end
S = [table(values, VariableNames="value") ...
     array2table(V, VariableNames="V_" + r.nodes.node') ...
     array2table(I, VariableNames="I_" + r.parts.name')];
end
