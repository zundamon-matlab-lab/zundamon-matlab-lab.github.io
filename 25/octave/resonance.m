% 外から揺らして、揺らす速さと振れ幅の関係（共振）を調べる（説明用の例）
% ずんだもんmatlab研究室 25本目「ばねの振動を ode45 で解く」
m = 1;  k = 100;
F0 = 1;  c = 2;
W = 2:0.5:20;              % 揺らす速さ [rad/s]
A = zeros(size(W));        % 振れ幅をためる
for i = 1:numel(W)
    w = W(i);
    f = @(t, y) [y(2); (F0*cos(w*t) - k*y(1) - c*y(2)) / m];
    [t, Y] = ode45(f, 0:0.01:40, [0; 0]);
    A(i) = max(abs(Y(t > 20, 1)));   % 20 秒より後
end
plot(W, A, '-o')
xlabel('揺らす速さ w [rad/s]')
ylabel('振れ幅 [m]')
