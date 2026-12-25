function T = summarize(data, names, options)
%SUMMARIZE いくつもの試料の平均・標準偏差・標準誤差・信頼区間を、1 つの表にする
%   T = labtools.summarize(data, names)
%     data   セル配列。1 つの箱に 1 試料の測定値（個数は違ってよい）
%     names  試料の名前（data と同じ数）
%   T の列は name・n・mean・std・se・low・high（low〜high が信頼区間）。
%
%   例：labtools.summarize({[10.2 9.8 10.5], [12.1 12.6 11.9 12.4]}, ["A" "B"])

%   ずんだもんmatlab研究室 20本目「関数ファイルを作る」（説明用の例）
arguments
    data cell {mustBeNonempty}
    names string
    options.Confidence (1,1) double = 0.95
end
if numel(names) ~= numel(data)
    error("labtools:nameCount", "試料は %d 個、名前は %d 個です。", numel(data), numel(names))
end

count = numel(data);
n = zeros(count, 1);
[average, deviation, se, low, high] = deal(zeros(count, 1));
for k = 1:count
    [average(k), deviation(k), se(k), d] = labtools.spread(data{k}, Confidence=options.Confidence);
    n(k)    = d.n;
    low(k)  = d.low;
    high(k) = d.high;
end
T = table(names(:), n, average, deviation, se, low, high, ...
    VariableNames=["name" "n" "mean" "std" "se" "low" "high"]);
end
