function t = tValue(confidence, df)
%TVALUE t 分布で、まん中の confidence（0.95 など）が入る幅。df は自由度
%   private フォルダーの中の関数は、すぐ上のフォルダー（+labtools）の関数からだけ使える。
%   外から見せたくない部品を、ここに置く。
%   Statistics and Machine Learning Toolbox の tinv(1 - (1-confidence)/2, df) と同じ値。
%
%   ずんだもんmatlab研究室 20本目「関数ファイルを作る」（説明用の例）
z = betaincinv(1 - confidence, df/2, 0.5);
t = sqrt(df.*(1 - z)./z);
end
