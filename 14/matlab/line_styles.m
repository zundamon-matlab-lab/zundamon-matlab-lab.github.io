% 白黒でも見分けられるように、線の種類と印を変える（説明用の例）
% ずんだもんmatlab研究室 14本目「論文・発表に使えるグラフ」
x = 0:10;
figure
plot(x, 2*x, '-ok', 'LineWidth', 1.5)          % 実線と丸
hold on
plot(x, 1.5*x + 2, '--^k', 'LineWidth', 1.5)   % 破線と三角
plot(x, x + 5, ':sk', 'LineWidth', 1.5)        % 点線と四角
hold off
xlabel('x')
ylabel('y')
legend('条件A', '条件B', '条件C', 'Location', 'northwest')
