function r = estimateDamping(t, x, options)
%ESTIMATEDAMPING 自由に揺れて止まっていくデータから、減衰比と固有の速さを求める
%   r = estimateDamping(t, x) の t は時刻 [s]、x は位置（単位は何でもよい）。
%   r は構造体：
%     zeta    減衰比          omega0  ダンパーがないときの速さ [rad/s]
%     omegaD  実際の速さ      decayRate  小さくなる速さ [1/s]
%     tPeak, size  使った「山と谷」の間の時刻と、その間の高さの差の半分
%     model   当てはめた式（r.model(t) で位置を計算できる。中心のずれも含む）
%
%   山と谷を交互に見つけて、となりどうしの高さの差の対数に直線を引く（対数減衰率の考え方）。
%   差を使うので、中心が 0 からずれていても（センサーの 0 点のずれ）、そのまま使える。
%   MinSize より小さい揺れは使わない（初めの揺れとの比。はじめは 0.05）。
%
% ずんだもんmatlab研究室 25本目「ばねの振動を ode45 で解く」（説明用の例）
arguments
    t (:,1) double {mustBeFinite}
    x (:,1) double {mustBeFinite}
    options.MinSize (1,1) double {mustBePositive, mustBeLessThan(options.MinSize, 1)} = 0.05
end
if numel(t) ~= numel(x) || any(diff(t) <= 0)
    error("estimateDamping:badData", "t と x を同じ数にして、時刻の小さい順に並べます。")
end

% ---- 山と谷を見つける（ばらつきの小さなギザギザは、けわしさで除く） ----
limit = options.MinSize*(max(x) - min(x));
isTop = islocalmax(x, MinProminence=limit);
isBottom = islocalmin(x, MinProminence=limit);
k = find(isTop | isBottom);
if numel(k) < 4
    error("estimateDamping:tooFewPeaks", "山と谷が %d 個しかありません。揺れが 2 往復より長く続くデータが必要です。", numel(k))
end
if any(isTop(k(1:end-1)) == isTop(k(2:end)))
    error("estimateDamping:notAlternating", "山と谷が交互に並んでいません。ばらつきを減らすか、MinSize を大きくします。")
end

% ---- 1 つ 1 つの山・谷のまわりに放物線を当てはめて、頂点を細かく読む ----
half = mean(diff(t(k)));                  % 半往復の時間
tTop = zeros(size(k));
xTop = zeros(size(k));
for i = 1:numel(k)
    near = abs(t - t(k(i))) <= half/6;
    if nnz(near) < 4
        error("estimateDamping:tooCoarse", "点が粗すぎます。1 往復に 40 点くらいは測ってください。")
    end
    c = polyfit(t(near) - t(k(i)), x(near), 2);
    shift = -c(2)/(2*c(1));
    tTop(i) = t(k(i)) + shift;
    xTop(i) = polyval(c, shift);
end

% ---- 高さの差の対数に直線を引く ----
r.tPeak = (tTop(1:end-1) + tTop(2:end))/2;
r.size  = abs(diff(xTop))/2;
decay = polyfit(r.tPeak, log(r.size), 1);
period = polyfit((1:numel(k))', tTop, 1); % 傾きが半往復の時間
r.decayRate = -decay(1);
r.omegaD    = pi/period(1);
r.omega0    = hypot(r.omegaD, r.decayRate);
r.zeta      = r.decayRate/r.omega0;
if r.zeta <= 0
    error("estimateDamping:notDecaying", "揺れが小さくなっていません。")
end

% ---- 求めた速さで、振れ幅・始まりの位置・中心を最小二乗で決める ----
basis = @(s) [exp(-r.decayRate*s).*cos(r.omegaD*s), exp(-r.decayRate*s).*sin(r.omegaD*s), ones(size(s))];
coef = basis(t) \ x;
r.model = @(s) reshape(basis(s(:))*coef, size(s));
end
