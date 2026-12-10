% 時定数を変えてエネルギーをくらべる（説明用の例）
% ずんだもんmatlab研究室 27本目「式を integral で積分する」
R = 10;
tau = 0.5;
I = @(t) 2 * exp(-t / tau);
p = @(t) R * I(t).^2;
tau = 1;
integral(p, 0, Inf)            % 10.0000 のまま（I と p は tau = 0.5 を覚えている）
I = @(t) 2 * exp(-t / tau);    % 作り直す
p = @(t) R * I(t).^2;
integral(p, 0, Inf)            % 20.0000
% 時定数も関数の材料にする（関数のパラメーター化）
p = @(t, tau) R * (2 * exp(-t / tau)).^2;
integral(@(t) p(t, 1), 0, Inf)        % 20.0000
for tau = [0.25 0.5 1]
    W = integral(@(t) p(t, tau), 0, Inf);
    fprintf('時定数 %g 秒：%.2f J\n', tau, W);
end
