function id = eventNumber(t, E)
%EVENTNUMBER 1 つ 1 つの記録が、何番目の区間に入っているかの番号
%   id = eventNumber(t, E) は、t と同じ数の番号を返す。E は findEvents の表。
%   どの区間でもない記録は 0。id == 2 のような条件で、その区間の行だけを取り出せる。
%
% ずんだもんmatlab研究室 6本目「条件でデータを探す」（説明用の例）
arguments
    t (:,1) double
    E table
end
id = zeros(size(t));
for k = 1:height(E)
    id(t >= E.tStart(k) & t <= E.tEnd(k)) = k;
end
end
