% サインとコサインのグラフを重ねて描く（説明用の例）
% ずんだもんmatlab研究室 2本目「MATLABを動かしてみる」
x = 0:0.1:2*pi;
plot(x, sin(x))
hold on
plot(x, cos(x))
title('サインとコサイン')
legend('sin', 'cos')
grid on
hold off
