function r = fitTimeConstant(t, v)
%FITTIMECONSTANT 充電・放電・立ち上がりのデータから、時定数と 95% 信頼区間を求める
%   v(t) = final + (start - final)*exp(-t/tau) を、最小二乗で当てはめる。
%   対数をとらないので、落ち着く電圧がわからなくても使え、落ち着いた所の点も使える。
%
%   r は構造体：
%     tau・tauError・tauInterval   時定数 [s]・その標準誤差・95% 信頼区間
%     start・final                 はじめの電圧・落ち着く電圧
%     rmse                         ずれの大きさ [V]（点のばらつきのめやす）
%     model                        当てはめた式（r.model(t)）
%   信頼区間は、点ごとのばらつきが互いに関係なく、同じ大きさだと考えて計算する。
%
% ずんだもんmatlab研究室 39本目「分圧とRC回路」（説明用の例）
arguments
    t (:,1) double {mustBeFinite}
    v (:,1) double {mustBeFinite}
end
n = numel(t);
if numel(v) ~= n || n < 5 || any(diff(t) <= 0)
    error("fitTimeConstant:badData", "t と v を同じ数（5 個以上）にして、t の小さい順に並べます。")
end

% tau を 1 つ決めると、残りの 2 つ（final と start-final）は A\b で決まる。
% だから、tau だけを動かして、ずれがいちばん小さくなる所を探せばよい。
s = t - t(1);
basis = @(q) [ones(n, 1) exp(-s/exp(q))];        % q = log(tau) で探すと、tau は必ず正
cost  = @(q) norm(basis(q)*(basis(q)\v) - v);
range = log([min(diff(s))/3, 20*s(end)]);
tries = linspace(range(1), range(2), 60);
[~, i] = min(arrayfun(cost, tries));
if i == 1 || i == numel(tries)
    error("fitTimeConstant:notExponential", "時定数が決まりません。変化の途中から落ち着くまでのデータが必要です。")
end
q = fminbnd(cost, tries(i-1), tries(i+1), optimset("TolX", 1e-10));
tau = exp(q);
c = basis(q)\v;

J = [basis(q), c(2)*s/tau^2.*exp(-s/tau)];       % final・(start-final)・tau を少し変えたときの変化
freedom = n - 3;
variance = cost(q)^2/freedom;
covariance = variance*inv(J'*J);                 %#ok<MINV>  ここでは逆行列の値そのものが要る
x = betaincinv(0.05, freedom/2, 0.5);            % t 分布の両側 5% の点（Statistics の tinv と同じ値）
tCritical = sqrt(freedom*(1 - x)/x);

r.tau = tau;
r.tauError = sqrt(covariance(3, 3));
r.tauInterval = tau + [-1 1]*tCritical*r.tauError;
r.start = c(1) + c(2);
r.final = c(1);
r.rmse = sqrt(variance);
r.model = @(x) c(1) + c(2)*exp(-(x - t(1))/tau);
end
