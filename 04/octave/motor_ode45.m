% 慣性モーメント J を変えて、回転の速さを ode45 で計算して比べる（説明用の例）
% ずんだもんmatlab研究室 4本目「Simulinkってなに？」
% 式：J × (回転の速さの増え方) = T − b × (回転の速さ)
T = 1;          % トルク [N·m]
b = 0.01;       % ブレーキの係数
Js = [0.01 0.02];            % 慣性モーメントを 2 通り
figure; hold on
for J = Js
    f = @(t, w) (T - b*w) / J;          % 回転の速さの増え方
    [t, w] = ode45(f, [0 10], 0);       % 0〜10 秒、最初は 0（止まっている）
    plot(t, w)
    fprintf('J = %.2f : 10 秒後 %.4f rad/s（式で求めた値 %.4f）\n', ...
            J, w(end), T/b * (1 - exp(-b*10/J)))
end
hold off
xlabel('時間 [s]'); ylabel('回転の速さ [rad/s]')
legend('J = 0.01', 'J = 0.02', 'Location', 'southeast')
grid on
