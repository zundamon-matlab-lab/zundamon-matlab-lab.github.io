% 乱数で測定をまねて、正規分布の目安と標準誤差を調べる（説明用の例）GNU Octave 用
% ずんだもんmatlab研究室 17本目「測った値のばらつき」
% 動画の 7:45〜15:00 と同じ順番。乱数の値は MATLAB と GNU Octave で違う（動画の数は Octave の例）
rng(0)                            % 同じ乱数をもう一度出したいとき
y = 5 + 0.02 * randn(1, 1000);    % 平均 5 V・標準偏差 0.02 V の測定を1000回まねる
mean(y)
std(y)
figure
hist(y, 30)
% 出す前に毎回 rng(0) に戻すと、2回とも同じ3つの数が出る
rng(0)
randn(1, 3)
rng(0)
randn(1, 3)
% 正規分布の目安（約68%・約95%）を、決めた 5 と 0.02 で確かめる
mean(abs(y - 5) <= 0.02)
mean(abs(y - 5) <= 0.04)
% 20回の測定を1000組まねて、平均のばらつき（標準誤差）を見る
Y = 5 + 0.02 * randn(20, 1000);   % 縦の1列 = 20回の測定1組
size(Y)
M = mean(Y);                      % 列ごとの平均（1行×1000列）
size(M)
std(M)
0.02 / sqrt(20)
figure
hist(y, 30)
hold on
hist(M, 30)
hold off
legend('1回ずつの値', '20回の平均')
% つまずきやすいところ1：行ごとに計算するときは、最後に 2
size(mean(Y, 2))
size(std(Y, 0, 2))                % 真ん中の 0 は（数 − 1）で割る印
% つまずきやすいところ2：NaN（欠けた値）が入ると、答えも NaN
z = [5.01 4.99 NaN 5.02];
std(z)
std(z, 'omitnan')                 % NaN を飛ばす
std(z, 'omitnan') / sqrt(sum(~isnan(z)))   % 標準誤差は、NaN を除いた個数で割る
