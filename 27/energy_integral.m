% エネルギーを integral で求める（説明用の例）
% ずんだもんmatlab研究室 27本目「式を integral で積分する」
R = 10;  I0 = 2;  tau = 0.5;   % Ω、A、秒
I = @(t) I0 * exp(-t / tau);
p = @(t) R * I(t).^2;
W1 = integral(p, 0, 1);
Wall = integral(p, 0, Inf);
E = @(te) integral(p, 0, te);
t95 = fzero(@(te) E(te) - 0.95 * Wall, ...
            [0, 5*tau]);
fprintf('0〜1 秒：%.2f J\n', W1);
fprintf('全部：%.2f J\n', Wall);
fprintf('95%% に届く時刻：%.3f 秒\n', t95);
