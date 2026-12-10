% 抵抗で熱に変わるエネルギーと、95% に届く時刻（説明用の例）
% ずんだもんmatlab研究室 27本目「式を integral で積分する」
R = 10;                        % 抵抗 [Ω]
tau = 0.5;                     % 電流の時定数 [s]
I = @(t) 2 * exp(-t / tau);    % 電流 [A]
p = @(t) R * I(t).^2;          % 電力 [W]
integral(p, 0, 1)              % 0〜1 秒のエネルギー [J]：9.8168
integral(p, 0, Inf)            % 全部のエネルギー [J]：10.0000
E = @(te) integral(p, 0, te);  % te 秒までのエネルギー
[E(0.25) E(0.5) E(0.75) E(1)]  % 6.3212 8.6466 9.5021 9.8168
te = 0:0.05:2;
W = zeros(size(te));
for k = 1:numel(te)
    W(k) = E(te(k));           % 上のはしは1つずつ渡す
end
plot(te, W)
xlabel('時間 [s]'); ylabel('エネルギー [J]')
fzero(@(te) E(te) - 9.5, 0.5)  % 9.5 J に届く時刻 [s]：0.7489
