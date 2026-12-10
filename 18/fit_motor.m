% モーターの回転の速さに、式を当てはめる（説明用の例）
% ずんだもんmatlab研究室 18本目「データに式を当てはめる」
t = 0:0.25:3;                          % 時刻 [s]
w = [0.0 17.5 29.6 38.9 44.3 45.3 ...  % 速さ [rad/s]
     48.0 47.6 50.0 49.1 50.6 49.2 50.1];
t = t(:);  w = w(:);   % 縦の並びにそろえる
% 式（p(1) が a、p(2) が τ）と、ずれの2乗の合計
model = @(p, t) p(1) .* (1 - exp(-t ./ p(2)));
E = @(p) sum((w - model(p, t)).^2);
% 初期値は、グラフから読んだ値
[p, fval, exitflag] = fminsearch(E, [50 0.5]);
fprintf('a = %.2f rad/s, tau = %.3f s\n', p(1), p(2));
exitflag
% 上：点と当てはめた曲線、下：残差
t2 = linspace(0, 3, 200);
subplot(2, 1, 1)
plot(t, w, 'o', t2, model(p, t2))
subplot(2, 1, 2)
plot(t, w - model(p, t), 'o', [0 3], [0 0], '--')
