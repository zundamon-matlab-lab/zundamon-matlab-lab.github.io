function T = evaluateDivider(R1, R2, spec)
%EVALUATEDIVIDER 分圧の抵抗の組を、いちばん悪い条件まで含めて調べる
%   R1（入力側）と R2（0 V 側）[Ω] は、1 つの数でも、同じ数の並びでもよい。
%   spec は構造体：
%     vin        ふだんの入力の、いちばん大きい電圧 [V]
%     vinMax     まちがって出るかもしれない、最大の電圧 [V]
%     limit      記録する装置に入れてよい電圧の上限 [V]
%     loadR      記録する装置の入力抵抗 [Ω]（とても大きいなら Inf）
%     tolerance  抵抗のばらつき（±5% なら 0.05）
%     maxCurrent センサーから流してよい電流 [A]
%     maxDrop    装置をつないだときに、出力が下がってよい割合（1% なら 0.01）
%
%   T は 1 行が 1 組の表：
%     vout_V      ふだんの出力        lowest_V・highest_V  ばらつきを入れた最小・最大
%     current_mA  流れる電流の最大    drop_percent  装置をつなぐことで下がる割合
%     sourceR_ohm 出力側から見た抵抗（R1 と R2 の並列）   ok  全部の条件を満たすか
%
%   highest_V は、入力が vinMax、R1 が小さめ、R2 が大きめで、装置をつながないとき。
%
% ずんだもんmatlab研究室 39本目「分圧とRC回路」（説明用の例）
arguments
    R1 (:,1) double {mustBePositive}
    R2 (:,1) double {mustBePositive}
    spec (1,1) struct
end

parallel = @(a, b) 1./(1./a + 1./b);             % b が Inf でも計算できる形
divide = @(v, top, bottom) v.*bottom./(top + bottom);
low  = 1 - spec.tolerance;
high = 1 + spec.tolerance;

open_V       = divide(spec.vin, R1, R2);
vout_V       = divide(spec.vin, R1, parallel(R2, spec.loadR));
lowest_V     = divide(spec.vin, high*R1, parallel(low*R2, spec.loadR));
highest_V    = divide(spec.vinMax, low*R1, high*R2);
current_mA   = spec.vinMax./(low*R1 + parallel(low*R2, spec.loadR))*1e3;
drop_percent = (1 - vout_V./open_V)*100;
sourceR_ohm  = parallel(R1, R2);
ok = highest_V <= spec.limit & current_mA <= spec.maxCurrent*1e3 & drop_percent <= spec.maxDrop*100;
T = table(R1, R2, vout_V, lowest_V, highest_V, current_mA, drop_percent, sourceR_ohm, ok);
end
