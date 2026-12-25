% ニュートン法が、始める値によってうまくいかない例（説明用の例）
% ずんだもんmatlab研究室 26本目「while で収束するまで繰り返す」
% x^2 - 2 を x = 0 から始めると、傾きが 0 で、0 で割ってしまう
f = @(x) x.^2 - 2;
df = @(x) 2*x;
x = 0;
dx = f(x) / df(x)
% atan(x) が 0 になるのは x = 0。1 から始めると近づき、2 から始めると遠ざかる
g = @(x) atan(x);
dg = @(x) 1 / (1 + x^2);   % atan の傾き（微分）
for x0 = [1 2]
    x = x0;
    fprintf('%d から：', x0);
    for i = 1:3
        x = x - g(x) / dg(x);
        fprintf('%10.4f', x);
    end
    fprintf('\n');
end
