% 3人分の点数を、関数 judge でまとめて判定する（説明用の例）
% ずんだもんmatlab研究室 3本目「繰り返しと条件分岐」
scores = [85 40 72];
for k = 1:3
    disp(judge(scores(k)))
end
