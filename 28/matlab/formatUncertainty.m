function s = formatUncertainty(value, sd, unit)
%FORMATUNCERTAINTY 「値 ± 標準偏差」を、けたをそろえた文字にする
%   formatUncertainty(50.0052, 0.5384, "Ω") は "(50.01 ± 0.54) Ω"。
%   標準偏差を 2 けた（有効数字）にして、値も同じ小数の位まで書く。
%   途中の計算では丸めず、最後に書くときだけ使う。
%
% ずんだもんmatlab研究室 28本目「誤差の伝わり方を調べる」（説明用の例）
arguments
    value (1,1) double {mustBeFinite}
    sd (1,1) double {mustBePositive, mustBeFinite}
    unit (1,1) string = ""
end

sd = round(sd, 2, "significant");
places = 1 - floor(log10(sd));               % 小数点の下に何けた書くか（負なら 10 の位などで丸める）
shown = max(places, 0);
s = sprintf("(%.*f ± %.*f)", shown, round(value, places), shown, sd);
if unit ~= ""
    s = s + " " + unit;
end
end
