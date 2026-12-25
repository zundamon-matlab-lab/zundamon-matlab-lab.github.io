function [f0, width] = fitResonance(f, psd)
%FITRESONANCE パワースペクトル密度のいちばん高い山から、共振の周波数と山の幅を読む
%   [f0, width] = fitResonance(f, psd) は、共振の周波数 f0 [Hz] と、高さが半分になる所の
%   幅 width [Hz] を返す。減衰比は、およそ width/(2*f0)（減衰が小さいとき）。
%
%   共振の山のまわりでは、密度の逆数がほぼ 2 次式になる。山の頂上の 1 点だけでなく、
%   高さが 3 割以上の点を全部使って 2 次式を当てはめるので、ばらつきに強い。
%   ウェルチ法の 1 区間が短いと、山がならされて、幅は本当より広く出る。
%
% ずんだもんmatlab研究室 10本目「FFT で周波数を調べる」（説明用の例）
arguments
    f (:,1) double {mustBeFinite}
    psd (:,1) double {mustBeNonnegative}
end

[top, k] = max(psd);
first = k;                                                % 頂上から左右へ、3 割を切る所までたどる
while first > 1 && psd(first-1) >= 0.3*top
    first = first - 1;
end
last = k;
while last < numel(psd) && psd(last+1) >= 0.3*top
    last = last + 1;
end
if last - first < 4 || first == k || last == k
    error("fitResonance:tooFewPoints", "山にかかる点が少なすぎます。1 区間をもっと長くしてください。")
end
u = f(first:last) - f(k);
weight = psd(first:last);                                 % 逆数のばらつきは、逆数の大きさに比例する
c = ([u.^2 u ones(size(u))].*weight)\ones(size(u));       % 1/psd = c1 u^2 + c2 u + c3
f0 = f(k) - c(2)/(2*c(1));
width = 2*sqrt(max(c(3)/c(1) - (c(2)/(2*c(1)))^2, 0));
if c(1) <= 0 || width == 0
    error("fitResonance:notResonance", "共振の山の形になっていません。")
end
end
