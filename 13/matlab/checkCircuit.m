function parts = checkCircuit(parts)
%CHECKCIRCUIT 部品の表を確かめて、形をそろえる。解けない回路なら、理由をエラーで伝える
%   parts に必要な列は name・type・from・to・value（書き方は solveCircuit のヘルプ）。
%
%   数を計算する前に、つなぎ方だけでわかる「解けない理由」を 2 つ調べる。
%     ・基準の点（0）まで、抵抗か電圧源でつながっていない点がある → 電圧が決まらない
%     ・電圧源だけで輪ができている → 電圧が矛盾するか、流れる電流が決まらない
%
% ずんだもんmatlab研究室 13本目「連立方程式を行列で解く」（説明用の例）
arguments
    parts table {mustBeNonempty}
end

wanted = ["name" "type" "from" "to" "value"];
missingColumns = setdiff(wanted, string(parts.Properties.VariableNames), "stable");
if ~isempty(missingColumns)
    error("checkCircuit:missingColumn", "列がありません：%s", join(missingColumns, "、"))
end
parts = parts(:, wanted);
parts.name = string(parts.name);
parts.type = upper(string(parts.type));
parts.from = nodeName(parts.from);
parts.to   = nodeName(parts.to);

% ---- 部品ごとの確かめ ----
stopIf(~ismember(parts.type, ["R" "V" "I"]), "unknownType", "type は R・V・I のどれかにします")
stopIf(~isfinite(parts.value), "badValue", "値が数になっていません")
stopIf(parts.type == "R" & parts.value <= 0, "badValue", "抵抗は 0 より大きい値にします")
stopIf(parts.from == parts.to, "selfLoop", "両はしが同じ点につながっています")
[~, first] = unique(parts.name);
stopIf(~ismember((1:height(parts))', first), "duplicateName", "同じ名前の部品があります")

% ---- つなぎ方の確かめ（点を丸、部品を線とみなした図で調べる） ----
nodes = unique([parts.from; parts.to]);
if ~ismember("0", nodes)
    error("checkCircuit:noGround", "基準の点がありません。0 V とみなす点の名前を 0 か GND にします。")
end
[~, a] = ismember(parts.from, nodes);
[~, b] = ismember(parts.to, nodes);
fixes = parts.type ~= "I";                % 電流源は、つながっていても電圧を決めない
group = conncomp(graph(a(fixes), b(fixes), [], numel(nodes)));
floating = nodes(group ~= group(nodes == "0"));
if ~isempty(floating)
    error("checkCircuit:floatingNode", ...
        "基準の点まで、抵抗か電圧源でつながっていない点があります：%s", join(floating, "、"))
end
isV = parts.type == "V";
sources = graph(a(isV), b(isV), [], numel(nodes));
if numedges(sources) > numel(nodes) - max(conncomp(sources))   % 輪のない図より線が多い
    error("checkCircuit:voltageLoop", "電圧源だけで輪ができています：%s のどれか", join(parts.name(isV), "、"))
end

    function stopIf(bad, id, message)
        if any(bad)
            error("checkCircuit:" + id, "%s：%s", message, join(parts.name(bad), "、"))
        end
    end
end

function s = nodeName(s)
s = strip(string(s));
s(upper(s) == "GND") = "0";
if any(ismissing(s) | s == "")
    error("checkCircuit:missingNode", "つなぐ点（from・to）が空の部品があります。")
end
end
