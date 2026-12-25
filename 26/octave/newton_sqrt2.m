% x^2 - 2 = 0 をニュートン法で解いて、ルート2 を求める（説明用の例）
% ずんだもんmatlab研究室 26本目「while で収束するまで繰り返す」
f = @(x) x.^2 - 2;    % 0 にしたい式
df = @(x) 2*x;        % 傾き（f の微分）
% 手で1回ずつ
x = 1;
x = x - f(x) / df(x)
x = x - f(x) / df(x)
x = x - f(x) / df(x)
% while で収束するまで（50 回で必ず止める）
x = 1;
dx = 1;
n = 0;
while abs(dx) > 1e-10 && n < 50
    dx = f(x) / df(x);
    x = x - dx;
    n = n + 1;
end
n, x
format long
x
sqrt(2) - x
format short
