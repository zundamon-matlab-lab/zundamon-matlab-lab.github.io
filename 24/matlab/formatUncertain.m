function [valueText, errorText] = formatUncertain(value, uncertainty, options)
%FORMATUNCERTAIN 不確かさに合わせて、値のけたをそろえた文字を作る
%   [v, e] = formatUncertain(10.1667, 0.2028) は v = "10.17"、e = "0.20"。
%   不確かさ（標準誤差など）を有効数字 2 けたに丸め、値を同じ所で丸める。
%   Digits=1 で、不確かさを 1 けたにできる（"10.2" と "0.2"）。
%   並びを渡すと、同じ大きさの文字列の並びで返る。
%
%   不確かさがないとき（NaN か 0）は、値を有効数字 4 けたで出し、不確かさは "—" にする。
%   何けたにするかの決まりは、分野や投稿先で違う。手引きがあれば、それに合わせる。
%
% ずんだもんmatlab研究室 24本目「fprintf と sprintf」（説明用の例）
arguments
    value double {mustBeReal}
    uncertainty double {mustBeReal, mustBeSameSize(uncertainty, value)}
    options.Digits (1,1) double {mustBeMember(options.Digits, [1 2 3])} = 2
end
if any(uncertainty < 0, "all")
    error("formatUncertain:negative", "不確かさに、マイナスの数が入っています。")
end

valueText = strings(size(value));
errorText = strings(size(value));
for k = 1:numel(value)
    v = value(k);
    e = uncertainty(k);
    if ~isfinite(v)
        valueText(k) = "—";
        errorText(k) = "—";
        continue
    end
    if ~isfinite(e) || e == 0
        valueText(k) = sprintf("%.4g", v);
        errorText(k) = "—";
        continue
    end
    top = floor(log10(e));                          % いちばん上のけた（0.2028 なら -1）
    place = options.Digits - 1 - top;               % 小数点以下、何けたまで残すか
    if floor(log10(round(e, place)) + 1e-9) > top   % 0.0996 → 0.100 のように、丸めてけたが増えたとき
        place = place - 1;
    end
    shown = max(place, 0);                          % 100 の位などで丸めるときは、小数を出さない
    valueText(k) = sprintf("%.*f", shown, round(v, place) + 0);
    errorText(k) = sprintf("%.*f", shown, round(e, place));
end
end

function mustBeSameSize(a, b)
if ~isequal(size(a), size(b))
    error("formatUncertain:sizeMismatch", "値と不確かさの個数が違います。")
end
end
