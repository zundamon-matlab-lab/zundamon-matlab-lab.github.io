function S = summarizeInChunks(readPart, n, chunkSize)
%SUMMARIZEINCHUNKS 一度に読めない大きなデータを、小分けにして集計する
%   S = summarizeInChunks(readPart, n, chunkSize)
%     readPart    @(index) … 番号の範囲（例：1:100000）を渡すと、その値を返す関数
%     n           全部の点の数
%     chunkSize   1 回に読む点の数
%   返す表の列：n, total, mean, std, min, max。まとめて計算した答えと同じになる。
%
%   例：MAT ファイル（save(..., "-v7.3") で保存したもの）から、少しずつ読む
%     m = matfile("big.mat");
%     S = summarizeInChunks(@(i) m.V(i, 1).*m.I(i, 1), size(m, "V", 1), 1e6);
%
% ずんだもんmatlab研究室 32本目「for を使わずにまとめて計算」（説明用の例）
arguments
    readPart (1,1) function_handle
    n (1,1) double {mustBeInteger, mustBePositive}
    chunkSize (1,1) double {mustBeInteger, mustBePositive}
end

count = 0;
average = 0;
squares = 0;                                 % 平均との差の 2 乗の合計
low = Inf;
high = -Inf;
for first = 1:chunkSize:n
    index = first:min(first + chunkSize - 1, n);
    x = readPart(index);
    x = x(:);
    if numel(x) ~= numel(index)
        error("summarizeInChunks:size", "%d 個を頼んだのに、%d 個返ってきました。", numel(index), numel(x))
    end
    % 「ここまで」と「今の分」の平均・ばらつきを合わせる。全部をためておかなくてよい
    partMean = mean(x);
    step = partMean - average;
    newCount = count + numel(x);
    squares = squares + sum((x - partMean).^2) + step^2*count*numel(x)/newCount;
    average = average + step*numel(x)/newCount;
    count = newCount;
    low = min(low, min(x));
    high = max(high, max(x));
end
S = table(count, average*count, average, sqrt(squares/max(count - 1, 1)), low, high, ...
    VariableNames=["n" "total" "mean" "std" "min" "max"]);
end
