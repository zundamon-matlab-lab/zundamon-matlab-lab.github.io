function fit = fitModel(model, x, y, starts, options)
%FITMODEL 好きな式を当てはめ、パラメーターの信頼区間も求める（最小二乗法）
%   fit = fitModel(model, x, y, starts)
%     model   式。@(p, x) … の形の関数。p はパラメーターの並び
%     x, y    測ったデータ（縦に並べて使う）
%     starts  初めの値。1 行が 1 組。何行か渡すと、全部から探して一番よい答えを選ぶ
%   名前つきの指定：
%     Names=["a" "tau"]   パラメーターの名前（表に出る）
%     Sigma=s             点ごとの標準偏差。ばらつきの大きい点を軽く見る
%     AbsoluteSigma=true  Sigma が本当の大きさのとき（false なら大小の比だけを使う）
%     Confidence=0.95     信頼区間の割合
%
%   返す構造体の主な中身：
%     p, parameters   答えと、標準誤差・信頼区間の表
%     correlation     答えどうしの相関。±1 に近いと、2 つを別々に決めにくい
%     sse, s, r2      残差の 2 乗の合計、残差の標準偏差、決定係数
%     aicc            式の選び方の目安（compareModels で使う）
%     search          どの初めの値から、どこに着いたか
%     curve           当てはめた式。fit.curve(x) で値を計算できる
%
%   信頼区間は、答えのまわりで式をまっすぐとみなした近似。
%
% ずんだもんmatlab研究室 18本目「データに式を当てはめる」（説明用の例）
arguments
    model (1,1) function_handle
    x (:,1) double {mustBeFinite}
    y (:,1) double {mustBeFinite}
    starts (:,:) double {mustBeFinite, mustBeNonempty}
    options.Names (1,:) string = "p" + (1:size(starts, 2))
    options.Sigma (:,1) double {mustBePositive} = 1
    options.AbsoluteSigma (1,1) logical = false
    options.Confidence (1,1) double {mustBePositive, mustBeLessThan(options.Confidence, 1)} = 0.95
end

n = numel(y);
nParam = size(starts, 2);
if numel(x) ~= n
    error("fitModel:sizeMismatch", "x と y の数が違います（%d と %d）。", numel(x), n)
end
if n <= nParam
    error("fitModel:tooFewPoints", "パラメーター %d 個には、点が %d 個以上必要です。", nParam, nParam + 1)
end
if ~isequal(size(model(starts(1, :), x)), [n 1])
    error("fitModel:modelSize", "式の答えが %d 行 1 列になりません。.* や ./ の点を確かめてください。", n)
end
weight = ones(n, 1)./options.Sigma;

% いろいろな初めの値から探す
found = nan(size(starts));
sse = inf(size(starts, 1), 1);
exitflag = nan(size(starts, 1), 1);
for k = 1:size(starts, 1)
    [found(k, :), sse(k), exitflag(k)] = searchFrom(starts(k, :));
end
[bestSse, best] = min(sse);
p = found(best, :);
if ~isfinite(bestSse)
    error("fitModel:noAnswer", "どの初めの値からも、答えが見つかりませんでした。")
end
if exitflag(best) ~= 1
    warning("fitModel:notConverged", "探す回数の上限で止まりました。初めの値を見直してください。")
end

% 答えの確からしさ：少し動かしたときの式の変わり方（ヤコビ行列）から求める
df = n - nParam;
J = numericJacobian(model, p, x).*weight;
size1 = vecnorm(J);
[~, R] = qr(J./size1, 0);
if any(size1 == 0) || rcond(R) < 1e-7
    warning("fitModel:notIdentifiable", "このデータでは、パラメーターを別々に決めきれません。")
    covariance = nan(nParam);
else
    rInv = (R \ eye(nParam))./size1';
    covariance = rInv*rInv';
    if ~options.AbsoluteSigma
        covariance = covariance*bestSse/df;
    end
end
se = sqrt(diag(covariance));
b = betaincinv(options.Confidence, 1/2, df/2);
half = sqrt(df*b/(1 - b))*se;                 % t 分布の幅 × 標準誤差

estimate = p(:);
residual = y - model(p, x);
fit.model = model;
fit.p = p;
fit.parameters = table(estimate, se, estimate - half, estimate + half, ...
    VariableNames=["estimate" "se" "low" "high"], RowNames=options.Names);
fit.covariance = covariance;
fit.correlation = covariance./(se*se');
fit.residual = residual;
fit.sse = bestSse;                            % Sigma を渡したときは、重みつきの合計
fit.s = sqrt(bestSse/df);
fit.r2 = 1 - sum(residual.^2)/sum((y - mean(y)).^2);
k = nParam + 1;                               % 式のパラメーターと、ばらつきの大きさ
fit.aicc = n*log(bestSse/n) + 2*k + 2*k*(k + 1)/max(n - k - 1, 0);
fit.n = n;
fit.df = df;
fit.confidence = options.Confidence;
fit.search = table(starts, found, sse, exitflag, VariableNames=["start" "found" "sse" "exitflag"]);
fit.nSameAnswer = nnz(sse <= bestSse*(1 + 1e-6) + eps);
fit.curve = @(xNew) model(p, xNew);

    function [q, value, flag] = searchFrom(start)
        % fminsearch は大きさのちがうパラメーターが苦手なので、初めの値で割ってから探す。
        % 着いた所からもう一度始めて、よくならなくなるまでくり返す
        scale = abs(start);
        scale(scale == 0) = 1;
        opt = optimset(TolX=1e-9, TolFun=1e-10, MaxIter=4000, MaxFunEvals=8000);
        q = start./scale;
        value = Inf;
        for attempt = 1:10
            before = value;
            [q, value, flag] = fminsearch(@(r) cost(r.*scale), q, opt);
            if ~(value < before*(1 - 1e-9))
                break
            end
        end
        q = q.*scale;
    end

    function value = cost(q)
        value = sum(((y - model(q, x)).*weight).^2);
        if ~isreal(value) || isnan(value)
            value = Inf;                      % 計算できない所は「とても悪い」とみなす
        end
    end
end
