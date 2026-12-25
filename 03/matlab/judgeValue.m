function code = judgeValue(value, lower, upper)
%JUDGEVALUE 数 1 個を、下限・上限とくらべて判定する
%   code は "ok"（下限以上・上限以下）、"low"（下限より小さい）、
%   "high"（上限より大きい）、"missing"（測っていない）のどれか。
%   片方だけのときは、下限に -Inf、上限に Inf を渡す。
%
%   if に並び（ベクトル）を渡すと「全部が当てはまるときだけ」実行されてしまうので、
%   数は 1 個だけ受け取る。並びは judgeTable を使う。
%
% ずんだもんmatlab研究室 3本目「繰り返しと条件分岐」（説明用の例）
arguments
    value (1,1) double
    lower (1,1) double {mustBeNonNan}
    upper (1,1) double {mustBeNonNan}
end

if isnan(value)                 % NaN はどの数とくらべても false になるので、最初に調べる
    code = "missing";
elseif value < lower
    code = "low";
elseif value > upper
    code = "high";
else
    code = "ok";
end
end
