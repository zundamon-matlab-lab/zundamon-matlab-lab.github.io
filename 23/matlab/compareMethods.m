function C = compareMethods(signal, value)
%COMPAREMETHODS つなぎ方によるずれを、校正の点を 1 つずつ隠して見積もる
%   C = compareMethods(signal, value) は、両はし以外の点を 1 つずつ隠し、残りの点から
%   補間して、隠した値とどれだけずれるかを linear・pchip・spline で比べる。
%     rmsError  ずれの 2 乗平均の平方根
%     maxError  いちばん大きいずれ（絶対値）
%   点を隠すと間かくが 2 倍になるので、実際のずれより大きめに出る目安。
%   ここで差が小さければ、つなぎ方で悩まなくてよい。
%
% ずんだもんmatlab研究室 23本目「表の間の値を補間で求める」（説明用の例）
arguments
    signal (:,1) double {mustBeFinite}
    value (:,1) double {mustBeFinite}
end

n = numel(signal);
if numel(value) ~= n || n < 5
    error("compareMethods:size", "信号と値は、同じ数で 5 個以上にしてください。")
end
[signal, order] = sort(signal);
value = value(order);
methods = ["linear"; "pchip"; "spline"];
[rmsError, maxError] = deal(zeros(3, 1));
for m = 1:3
    miss = zeros(n - 2, 1);
    for k = 2:n-1
        keep = (1:n)' ~= k;
        miss(k-1) = interp1(signal(keep), value(keep), signal(k), methods(m)) - value(k);
    end
    rmsError(m) = sqrt(mean(miss.^2));
    maxError(m) = max(abs(miss));
end
C = table(rmsError, maxError, RowNames=methods);
end
