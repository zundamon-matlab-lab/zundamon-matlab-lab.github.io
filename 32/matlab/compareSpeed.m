function T = compareSpeed(task, sizes)
%COMPARESPEED いくつかの書き方が同じ答えになるかを確かめてから、速さをくらべる
%   T = compareSpeed(task, sizes) は、次の列をもつ表を返す。
%     task, label   お題と書き方の名前
%     n             点の数
%     seconds       1 回にかかる時間（timeit で何度も測った代表の値）
%     ratio         その点の数で、いちばん速い書き方の何倍か
%   task は vectorizationTasks が返す形。答えが 1 つでも違うと、エラーで止まる。
%   （速くても、答えが違えば意味がないため）
%
%   時間は、パソコン・MATLAB の版・そのとき動いているほかのソフトで変わる。
%
% ずんだもんmatlab研究室 32本目「for を使わずにまとめて計算」（説明用の例）
arguments
    task (1,1) struct
    sizes (1,:) double {mustBeInteger, mustBePositive}
end

m = numel(task.variants);
parts = cell(numel(sizes), 1);
for k = 1:numel(sizes)
    n = repmat(sizes(k), m, 1);
    data = task.prepare(sizes(k));
    answer = task.variants{end}(data{:});
    seconds = zeros(m, 1);
    for v = 1:m
        compute = task.variants{v};
        y = compute(data{:});
        if ~isequal(size(y), size(answer)) || any(abs(y - answer) > 1e-12*max(1, abs(answer)), "all")
            error("compareSpeed:differentAnswer", "%s：「%s」の答えが、「%s」と違います。", ...
                task.name, task.labels(v), task.labels(end))
        end
        seconds(v) = timeit(@() compute(data{:}));
    end
    label = task.labels(:);
    ratio = seconds/min(seconds);
    parts{k} = table(repmat(task.name, m, 1), label, n, seconds, ratio, ...
        VariableNames=["task" "label" "n" "seconds" "ratio"]);
end
T = vertcat(parts{:});
end
