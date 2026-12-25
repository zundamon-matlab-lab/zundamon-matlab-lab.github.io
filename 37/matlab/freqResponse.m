function H = freqResponse(num, den, w)
%FREQRESPONSE 伝達関数の周波数応答を、分子と分母の係数から計算する
%   H = freqResponse(num, den, w) は、G(s) = num(s)/den(s) の s に jw を入れた複素数を返す。
%   num・den は、s の次数が高い順の係数（たとえば 5/(0.5 s + 1) なら 5 と [0.5 1]）。
%   w は角周波数 [rad/s]。abs(H) が倍率（ゲイン）、angle(H) が位相 [rad] になる。
%
% ずんだもんmatlab研究室 37本目「伝達関数とボード線図」（説明用の例）
arguments
    num (1,:) double {mustBeNonempty, mustBeFinite}
    den (1,:) double {mustBeNonempty, mustBeFinite}
    w double {mustBeNonnegative}
end

H = polyval(num, 1i*w)./polyval(den, 1i*w);
end
