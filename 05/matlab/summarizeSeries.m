function S = summarizeSeries(D)
%SUMMARIZESERIES 横軸と測定値の表から、列ごとの個数・平均・最小・最大などをまとめる
%   D は loadMeasurements の表（1 列目が横軸、2 列目からが測定値）。NaN は飛ばして計算する。
%   S の列：
%     n / nMissing       使った点の数 / 欠けている点の数
%     average            測った値の平均（点の間隔がばらばらだと、時間で平均した値とはちがう）
%     lowest / atLowest  最小の値と、そのときの横軸（highest / atHighest は最大）
%     steepest           隣の点との変化の速さで、絶対値がいちばん大きいもの（値 ÷ 横軸）
%     steepestFrom       その変化が始まった点の横軸
%
% ずんだもんmatlab研究室 5本目「データを読み込んでグラフに」（説明用の例）
arguments
    D table
end
if width(D) < 2
    error("summarizeSeries:noValues", "2 列目からの測定値がありません。")
end

x = D{:, 1};
m = width(D) - 1;
name = string(D.Properties.VariableNames(2:end))';
[n, nMissing] = deal(zeros(m, 1));
[average, lowest, atLowest, highest, atHighest, steepest, steepestFrom] = deal(nan(m, 1));

for k = 1:m
    y = D{:, k+1};
    ok = ~isnan(y);
    n(k) = nnz(ok);
    nMissing(k) = nnz(~ok);
    if n(k) == 0
        continue                                 % 全部欠けている列は NaN のまま
    end
    xk = x(ok);
    yk = y(ok);
    average(k) = mean(yk);
    [lowest(k), i] = min(yk);
    atLowest(k) = xk(i);
    [highest(k), i] = max(yk);
    atHighest(k) = xk(i);
    dx = diff(xk);
    rate = diff(yk)./dx;
    rate(dx == 0) = NaN;                         % 横軸が同じ 2 点では、速さを決められない
    [~, i] = max(abs(rate));
    if ~isempty(i)
        steepest(k) = rate(i);
        steepestFrom(k) = xk(i);
    end
end
S = table(name, n, nMissing, average, lowest, atLowest, highest, atHighest, steepest, steepestFrom);
end
