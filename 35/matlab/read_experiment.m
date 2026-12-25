function T = read_experiment(file, columns, options)
%READ_EXPERIMENT 実験の CSV を readtable で読み、形を確かめて返す
%   T = read_experiment("data/step_12V.csv", ["t" "V" "i" "w"])
%   次のときは、理由を書いたエラーにする：列がない／数でない・欠けた所がある／時刻が増えていく順でない
%   時刻の列がないデータは TimeColumn="" とする。
%
% ずんだもんmatlab研究室 35本目「DCモーターの速度制御を要求仕様から論文の図まで」（説明用の例）
arguments
    file (1,1) string {mustBeFile}
    columns (1,:) string {mustBeNonempty}
    options.TimeColumn (1,1) string = "t"
end

T = readtable(file, VariableNamingRule="preserve");
lost = setdiff(columns, string(T.Properties.VariableNames), "stable");
if ~isempty(lost)
    error("read_experiment:missingColumn", "%s に、列 %s がありません。", file, join(lost, "・"))
end
T = T(:, columns);
for name = columns
    values = T.(name);
    if ~isnumeric(values) || any(~isfinite(values))
        error("read_experiment:badValue", "%s の列 %s に、欠けた所か、数でない所があります。", file, name)
    end
end
if options.TimeColumn ~= "" && any(diff(T.(options.TimeColumn)) <= 0)
    error("read_experiment:badTime", "%s の時刻が、増えていく順に並んでいません。", file)
end
end
