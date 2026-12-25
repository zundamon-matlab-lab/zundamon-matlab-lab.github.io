function R = whichProducts(A, B)
%WHICHPRODUCTS 2つの行列で、どの掛け算ができるかを大きさから調べる
%   R = whichProducts(A, B) は、5 通りの書き方について、できるか（possible）・
%   答えの大きさ（resultSize）・理由や注意（note）を表で返す。
%   「行列の次元が正しくない」というエラーが出たときに、直し方を探すのに使う。
%
%   決まり：*  は「左の列の数」と「右の行の数」が同じならできる（数 1 個との掛け算もできる）。
%           .* は、行の数・列の数のそれぞれが、同じか、どちらかが 1 ならできる。
%           片方が 1 のときは広げて計算するので、並びの向きを間違えてもエラーにならない。
%
% ずんだもんmatlab研究室 1本目「MATLABってそもそも何？」（説明用の例）
arguments
    A (:,:) double {mustBeNonempty}
    B (:,:) double {mustBeNonempty}
end

expression = ["A * B"; "A.' * B"; "A * B.'"; "A .* B"; "A .* B.'"];
a = size(A);
b = size(B);
left  = {a, flip(a), a, a, a};
right = {b, b, flip(b), b, flip(b)};

n = numel(expression);
possible   = false(n, 1);
resultSize = strings(n, 1);
note       = strings(n, 1);
for k = 1:n
    p = left{k};
    q = right{k};
    if k <= 3                            % 行列の掛け算
        if all(p == 1) || all(q == 1)
            possible(k) = true;
            resultSize(k) = sizeText(max(p, q));
            note(k) = "数 1 個との掛け算";
        elseif p(2) == q(1)
            possible(k) = true;
            resultSize(k) = sizeText([p(1) q(2)]);
        else
            note(k) = "左の列の数 " + p(2) + " と右の行の数 " + q(1) + " が違う";
        end
    else                                 % 同じ場所どうしの掛け算
        if all(p == q | p == 1 | q == 1)
            possible(k) = true;
            resultSize(k) = sizeText(max(p, q));
            if any(p ~= q)
                note(k) = sizeText(p) + " と " + sizeText(q) + " を広げて計算する";
            end
        else
            note(k) = "大きさ " + sizeText(p) + " と " + sizeText(q) + " が合わない";
        end
    end
end
R = table(expression, possible, resultSize, note);
end

function s = sizeText(v)
s = join(string(v), "×");
end
