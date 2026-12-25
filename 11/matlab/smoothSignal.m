function y = smoothSignal(x, method, window)
%SMOOTHSIGNAL 信号をなめらかにする 5 つの方法を、同じ書き方で使う
%   y = smoothSignal(x, method, window) の method は次のどれか。window は点の数。
%     "mean"       移動平均（窓の中の平均）
%     "gaussian"   近い点ほど重くする平均
%     "quadratic"  窓の中の点に 2 次の曲線を当てはめる（Savitzky-Golay）。山の高さが残りやすい
%     "median"     移動中央値。飛び出た値に強い
%     "past"       今と過去の点だけの平均。測りながら使えるが、遅れる
%
% ずんだもんmatlab研究室 11本目「測定データのノイズを減らす」（説明用の例）
arguments
    x (:,1) double {mustBeFinite}
    method (1,1) string {mustBeMember(method, ["mean" "gaussian" "quadratic" "median" "past"])}
    window (1,1) double {mustBeInteger, mustBePositive}
end

if window > numel(x)
    error("smoothSignal:windowTooLong", "窓の幅 %d 点が、データの %d 点より長くなっています。", window, numel(x))
end
if method == "quadratic" && window < 4
    error("smoothSignal:windowTooShort", "2 次の曲線を当てはめるには、窓を 4 点以上にしてください。")
end
switch method
    case "mean"
        y = movmean(x, window);
    case "gaussian"
        y = smoothdata(x, "gaussian", window);
    case "quadratic"
        y = smoothdata(x, "sgolay", window);
    case "median"
        y = movmedian(x, window);
    case "past"
        y = movmean(x, [window-1 0]);
end
end
