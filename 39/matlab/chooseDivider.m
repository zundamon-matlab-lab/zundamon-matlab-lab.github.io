function T = chooseDivider(spec, options)
%CHOOSEDIVIDER 売っている抵抗の全部の組から、条件を満たす分圧を探す
%   T = chooseDivider(spec) は、条件（evaluateDivider の spec）を全部満たす組を、
%   ふだんの出力が大きい順（装置の測れる範囲を広く使える順）に並べた表で返す。
%   出力がほぼ同じなら、流れる電流の小さい組を先にする。
%
%   Series   "E12"・"E24"（はじめの設定）・"E96"
%   Range    使う抵抗の範囲 [Ω]（はじめは 1 kΩ 〜 1 MΩ）
%   Count    返す組の数（はじめは 5）
%
% ずんだもんmatlab研究室 39本目「分圧とRC回路」（説明用の例）
arguments
    spec (1,1) struct
    options.Series (1,1) string = "E24"
    options.Range (1,2) double {mustBePositive} = [1e3 1e6]
    options.Count (1,1) double {mustBePositive, mustBeInteger} = 5
end

values = eSeries(options.Series, options.Range(1), options.Range(2));
[R1, R2] = ndgrid(values, values);
T = evaluateDivider(R1(:), R2(:), spec);
if ~any(T.ok)
    error("chooseDivider:noChoice", ...
        "条件を全部満たす組がありません（%d 組のうち、電圧 %d 組・電流 %d 組・下がり方 %d 組が合格）。" + ...
        "条件をゆるめるか、増幅器（ボルテージフォロワー）を間に入れます。", height(T), ...
        nnz(T.highest_V <= spec.limit), nnz(T.current_mA <= spec.maxCurrent*1e3), nnz(T.drop_percent <= spec.maxDrop*100))
end
T = T(T.ok, :);
T.rounded = round(T.vout_V, 2);                  % 10 mV 未満の差は、同じとみなす
T = sortrows(T, ["rounded" "current_mA"], ["descend" "ascend"]);
T = removevars(T(1:min(options.Count, height(T)), :), "rounded");
end
