% 差分法の結果を、手で解いた式（フーリエ級数）とくらべて答え合わせする（説明用の例）
% ずんだもんmatlab研究室 38本目「熱の伝わり方を差分法で」
% T = 100 − 80x/L − Σ 160/(nπ) × sin(nπx/L) × exp(−α(nπ/L)² t)（x と L は m、t は s、n = 1, 2, 3, …）
heat_rod                         % 先に heat_rod.m で 0〜120 秒を計算する（Thist・x・a・L ができる）
t1 = 10;                         % くらべる時刻 [s]（60 にも変えて試す）
n = 1:50;                        % 級数の項の数
c = 160./(n*pi) .* exp(-a*(n*pi/L).^2*t1);
Tex = 100 - 80*x/L - sin(x*n*pi/L)*c';
max(abs(Thist(:, t1 + 1) - Tex)) % いちばん大きいずれ [℃]
figure; plot(x*100, Thist(:, t1 + 1), 'o', x*100, Tex)
xlabel('場所 [cm]'); ylabel('温度 [℃]'); legend('差分法', '手で解いた式')
