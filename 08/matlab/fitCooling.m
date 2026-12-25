function result = fitCooling(t, y, roomTemp)
%FITCOOLING 冷め方の式 T(t) = Tr + (T0 - Tr) exp(-t/tau) を当てはめる
%   result は構造体：
%     T0    はじめの温度 [℃]
%     tau   時定数 [分]（室温との差が、およそ 37% になるまでの時間）
%     rmse  ずれの 2 乗の平均の平方根 [℃]
%     r2    決定係数
%     model 当てはめた式（result.model(t) で温度を計算できる）
%
%   室温 roomTemp は、測った値を渡す。まだ高いうちに測定を終えたデータから
%   室温まで一緒に求めようとすると、答えが大きくぶれるため。
%
% ずんだもんmatlab研究室 8本目「ファイルをまとめて処理」（説明用の例）
arguments
    t (:,1) double {mustBeFinite}
    y (:,1) double {mustBeFinite}
    roomTemp (1,1) double {mustBeFinite}
end

d = y - roomTemp;                        % 室温との差
if any(d <= 0)
    error("fitCooling:belowRoom", "室温 %.1f ℃ 以下の点があります。室温の設定を確かめてください。", roomTemp)
end

% 出発点：差の対数は直線になるので、polyfit で求める
p = polyfit(t, log(d), 1);
if p(1) >= 0
    error("fitCooling:notCooling", "温度が下がっていません。")
end
start = [exp(p(2)), log(-1/p(1))];       % [T0 - Tr, log(tau)]

% 仕上げ：温度のずれの 2 乗の合計を最小にする（log(tau) で探すと tau は必ず正）
shape = @(q, x) roomTemp + q(1)*exp(-x/exp(q(2)));
cost  = @(q) sum((shape(q, t) - y).^2);
opt = optimset("TolX", 1e-8, "TolFun", 1e-10, "MaxFunEvals", 4000, "MaxIter", 4000);
[q, sse, exitflag] = fminsearch(cost, start, opt);
if exitflag ~= 1
    warning("fitCooling:notConverged", "当てはめが終わりきっていません。")
end

result.T0    = roomTemp + q(1);
result.tau   = exp(q(2));
result.rmse  = sqrt(sse/numel(y));
result.r2    = 1 - sse/sum((y - mean(y)).^2);
result.model = @(x) shape(q, x);
end
