function s = compensatedSum(x)
%COMPENSATEDSUM 足し算でこぼれた分を取っておき、最後に戻す合計
%   s = compensatedSum(x) は、x の全部の合計を返す。
%
%   大きな数に小さな数を足すと、小さな数の下のけたが丸めで消える。
%   消えた分は (大きい方 − 足した答え) + 小さい方 で計算できるので、
%   それを別の変数 lost にためて、最後に足す（ノイマイヤーの方法）。
%   ふつうの sum で十分なことが多い。けたの違う数をたくさん足すときに使う。
%
% ずんだもんmatlab研究室 40本目「小数の計算のずれ」（説明用の例）
arguments
    x double {mustBeReal, mustBeFinite}
end

s = 0;
lost = 0;
for k = 1:numel(x)
    t = s + x(k);
    if abs(s) >= abs(x(k))
        lost = lost + ((s - t) + x(k));
    else
        lost = lost + ((x(k) - t) + s);
    end
    s = t;
end
s = s + lost;
end
