function name = gradeScore(score, borders, names)
%GRADESCORE 点数を、いくつかの段階に分ける（段階の数は好きに決められる）
%   name = gradeScore([85 40 72], [60 80], ["不合格" "合格" "よくできました"])
%   borders は小さい順の境目。境目ちょうどの点は、上の段階に入る。
%   names は境目より 1 つ多い。測っていない点（NaN）は "なし" になる。
%
% ずんだもんmatlab研究室 3本目「繰り返しと条件分岐」（説明用の例）
arguments
    score double
    borders (1,:) double {mustBeNonempty, mustBeFinite}
    names (1,:) string
end
if any(diff(borders) <= 0)
    error("gradeScore:badBorders", "境目は、小さい順に書いてください。")
end
if numel(names) ~= numel(borders) + 1
    error("gradeScore:nameCount", "境目が %d 個なら、名前は %d 個です。", numel(borders), numel(borders) + 1)
end

name = repmat("なし", size(score));
for k = 1:numel(score)
    if isnan(score(k))
        continue                            % この点は飛ばして、次の k へ
    end
    level = 1;
    for border = borders
        if score(k) < border
            break                           % これより上の境目は、調べなくてよい
        end
        level = level + 1;
    end
    name(k) = names(level);
end
end
