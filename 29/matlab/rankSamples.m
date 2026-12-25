function R = rankSamples(T, column, options)
%RANKSAMPLES 表を、1 つの列の順に並べ替えて、順位の列を付ける
%   R = rankSamples(T, "strength") は、strength の大きい順に行ごと並べ、
%   いちばん左に rank の列を足す。欠けた値の行は、最後に置いて順位を付けない。
%     Direction  "descend"（大きい順。既定）か "ascend"
%     Ties       同じ値の順位の決め方（"min"・"dense"・"mean"。rankOf を見る）
%     ThenBy     同じ値のときに次に見る列（小さい順。何列でもよい）
%   もとの表 T は変わらない。もう一度もとの順に戻せるように、row（もとの行の番号）も付ける。
%
% ずんだもんmatlab研究室 29本目「sort で並べ替える」（説明用の例）
arguments
    T table {mustBeNonempty}
    column (1,1) string
    options.Direction (1,1) string {mustBeMember(options.Direction, ["ascend" "descend"])} = "descend"
    options.Ties (1,1) string = "min"
    options.ThenBy (1,:) string = strings(1, 0)
end

columns = [column options.ThenBy];
lost = setdiff(columns, string(T.Properties.VariableNames), "stable");
if ~isempty(lost)
    error("rankSamples:missingColumn", "列がありません：%s", join(lost, "、"))
end
if ~isnumeric(T.(column))
    error("rankSamples:notNumber", "「%s」の列は数ではありません。", column)
end

R = T;
R.row = (1:height(T)).';
R = addvars(R, rankOf(T.(column), Direction=options.Direction, Ties=options.Ties), ...
    Before=1, NewVariableNames="rank");
directions = [options.Direction repmat("ascend", 1, numel(options.ThenBy))];
R = sortrows(R, columns, directions, MissingPlacement="last");   % 行ごと並べるので、組はこわれない
end
