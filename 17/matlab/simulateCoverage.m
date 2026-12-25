function C = simulateCoverage(n, sets, confidence, seed)
%SIMULATECOVERAGE 「95% 信頼区間」が本当に 95% 当たるかを、乱数で確かめる
%   n 回の測定を sets 組まね、それぞれの組で区間を作って、本当の平均をふくんだ割合を数える。
%   3 つの作り方を比べる。
%     平均 ± t × 標準誤差     … t 分布（describeData の方法）
%     平均 ± 1.96 × 標準誤差  … 回数が少ないことを無視した方法
%     平均 ± 標準誤差         … 論文の誤差棒でよく見る形
%
% ずんだもんmatlab研究室 17本目「測った値のばらつき」（説明用の例）
arguments
    n (1,1) double {mustBeInteger, mustBeGreaterThan(n, 1)}
    sets (1,1) double {mustBeInteger, mustBePositive} = 100000
    confidence (1,1) double {mustBePositive, mustBeLessThan(confidence, 1)} = 0.95
    seed (1,1) double {mustBeInteger, mustBeNonnegative} = 0
end

stream = RandStream("twister", Seed=seed);
Y = randn(stream, n, sets);                  % 本当の平均は 0、標準偏差は 1
ratio = abs(mean(Y))./(std(Y)/sqrt(n));      % 本当の平均とのずれは、標準誤差の何倍か
factor = [tCritical(confidence, n - 1); sqrt(2)*erfinv(confidence); 1];
hit = mean(ratio <= factor, 2);              % 3 行：区間の幅を変えたときに当たった割合
C = table(factor, hit, RowNames=["t" "normal" "one_se"]);
end
