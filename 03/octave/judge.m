% 点数を渡すと、合格か不合格かを返す関数（説明用の例）
% ずんだもんmatlab研究室 3本目「繰り返しと条件分岐」
function result = judge(score)
    if score >= 60
        result = '合格';
    else
        result = '不合格';
    end
end
