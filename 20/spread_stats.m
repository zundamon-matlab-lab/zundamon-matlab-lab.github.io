function [m, s, se] = spread_stats(x)
% SPREAD_STATS 平均・標準偏差・平均の標準誤差
%   [m, s, se] = spread_stats(x)
%   x：1つの試料の測定値（1行か1列）

%   平均・標準偏差・標準誤差を返す関数（説明用の例）
%   ずんだもんmatlab研究室 20本目「関数ファイルを作る」
n = numel(x);        % 値の数
m = mean(x);         % 平均
s = std(x);          % 標準偏差
se = s / sqrt(n);    % 平均の標準誤差
end
