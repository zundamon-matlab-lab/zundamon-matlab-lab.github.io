function tasks = vectorizationTasks()
%VECTORIZATIONTASKS 速さをくらべる「お題」と、その書き方の一覧
%   返すのは構造体の配列。1 つのお題は、次の中身をもつ。
%     name      お題の名前
%     prepare   @(n) … n 点のデータを作る関数（答えはセル配列）
%     labels    書き方の名前
%     variants  書き方（関数）のセル配列。最後のものを、答えの手本にする
%   自分の計算をくらべたいときは、同じ形で 1 つ足せばよい。
%
% ずんだもんmatlab研究室 32本目「for を使わずにまとめて計算」（説明用の例）

tasks(1).name = "電力 V.*I";
tasks(1).prepare = @(n) {5 + 0.2*randn(n, 1), 0.1 + 0.01*randn(n, 1)};
tasks(1).labels = ["for（入れ物なし）" "for（入れ物あり）" "まとめて .*"];
tasks(1).variants = {@powerGrow, @powerLoop, @(V, I) V.*I};

tasks(2).name = "マイナスを 0 に";
tasks(2).prepare = @(n) {randn(n, 1)};
tasks(2).labels = ["for と if" "x(x < 0) = 0" "max(x, 0)"];
tasks(2).variants = {@clipLoop, @clipIndex, @(x) max(x, 0)};

tasks(3).name = "5 点の移動平均";
tasks(3).prepare = @(n) {randn(n, 1)};
tasks(3).labels = ["for を 2 重" "conv" "movmean"];
tasks(3).variants = {@averageLoop, @(x) conv(x, ones(5, 1)/5, "valid"), ...
    @(x) movmean(x, 5, Endpoints="discard")};
end

function P = powerGrow(V, I)
% 入れ物を用意しないので、P は 1 つ増えるたびに大きくなる
P = [];
for k = 1:numel(V)
    P(k, 1) = V(k)*I(k); %#ok<AGROW> わざと（遅くなる書き方の見本）
end
end

function P = powerLoop(V, I)
P = zeros(size(V));                          % 答えの入れ物を先に用意する
for k = 1:numel(V)
    P(k) = V(k)*I(k);
end
end

function x = clipLoop(x)
for k = 1:numel(x)
    if x(k) < 0
        x(k) = 0;
    end
end
end

function x = clipIndex(x)
x(x < 0) = 0;
end

function y = averageLoop(x)
y = zeros(numel(x) - 4, 1);
for k = 1:numel(y)
    total = 0;
    for j = 0:4
        total = total + x(k + j);
    end
    y(k) = total/5;
end
end
