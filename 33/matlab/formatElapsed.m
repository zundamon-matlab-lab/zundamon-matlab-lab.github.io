function s = formatElapsed(d, options)
%FORMATELAPSED 長さ（duration）を「何時間何分何秒」の文字にする
%   formatElapsed(seconds(135)) は "2分15秒"、formatElapsed(seconds(3725)) は "1時間02分05秒"。
%   Decimals=1 で、秒を小数第 1 位まで出す。
%   先に、出す桁で丸めてから分けるので、59.96 秒が「0分60.0秒」にならず「1分00.0秒」になる。
%   マイナスは、長さを分けてから先頭に「-」を付ける。
%
% ずんだもんmatlab研究室 33本目「mod と floor で時刻を分ける」（説明用の例）
arguments
    d duration
    options.Decimals (1,1) double {mustBeInteger, mustBeNonnegative, mustBeLessThanOrEqual(options.Decimals, 3)} = 0
end
unit = 10^options.Decimals;
u = round(abs(seconds(d))*unit);                 % 出す桁を 1 とした整数（0.1 秒まで出すなら 0.1 秒単位）
h   = floor(u/(3600*unit));
m   = floor(mod(u, 3600*unit)/(60*unit));
sec = mod(u, 60*unit)/unit;
digits = 2 + (options.Decimals > 0)*(1 + options.Decimals);

s = strings(size(d));
for k = 1:numel(d)
    if isnan(u(k))
        s(k) = "不明";
        continue
    end
    if h(k) > 0
        s(k) = sprintf("%d時間%02d分%0*.*f秒", h(k), m(k), digits, options.Decimals, sec(k));
    else
        s(k) = sprintf("%d分%0*.*f秒", m(k), digits, options.Decimals, sec(k));
    end
    if d(k) < 0 && u(k) > 0
        s(k) = "-" + s(k);
    end
end
end
