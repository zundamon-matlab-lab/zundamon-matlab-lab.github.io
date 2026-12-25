function C = compareFillMethods(t, x, lengths, methods)
%COMPAREFILLMETHODS 測れている所をわざと隠して埋め、本当の値とのずれを調べる
%   lengths は、続けて隠す点の数（[1 2 3 6] など）。methods は埋め方の名前。
%   隠せる場所を 1 点ずつずらしながら全部試し、隠した点での「埋めた値 - 本当の値」を集める。
%   C の列：
%     method / nHidden / gap   埋め方 / 隠した点の数 / 前後の測れた時刻の間の長さ（真ん中の値）
%     nTrials                  試した場所の数
%     rmse                     ずれの 2 乗の平均の平方根
%     error95                  95 % の点が、このずれ以下に入る
%   このデータで試した結果なので、ふだんとちがう動きをした時間の欠けには当てはまらない。
%
% ずんだもんmatlab研究室 15本目「測ったデータの欠け（NaN）の扱い」（説明用の例）
arguments
    t (:,1) double {mustBeFinite}
    x (:,1) double
    lengths (1,:) double {mustBePositive, mustBeInteger}
    methods (1,:) string {mustBeMember(methods, ["linear" "pchip" "previous"])} = ["linear" "pchip"]
end
side = 3;                                        % 前後 3 点ずつ測れている所だけで試す
C = table();
for m = methods
    for len = lengths
        width = len + 2*side;
        d = [];
        gaps = [];
        for a = 1:numel(x) - width + 1
            window = a:a+width-1;
            truth = x(window);
            if any(isnan(truth))
                continue
            end
            hide = side + (1:len);
            test = truth;
            test(hide) = NaN;
            test = fillmissing(test, m, SamplePoints=t(window));
            d = [d; test(hide) - truth(hide)];                          %#ok<AGROW>
            gaps = [gaps; t(window(hide(end)+1)) - t(window(side))];    %#ok<AGROW>
        end
        if isempty(d)
            error("compareFillMethods:tooFewPoints", "%d 点を続けて隠せる場所がありません。", len)
        end
        sorted = sort(abs(d));
        row = table(m, len, median(gaps), numel(gaps), sqrt(mean(d.^2)), sorted(ceil(0.95*numel(d))), ...
            VariableNames=["method" "nHidden" "gap" "nTrials" "rmse" "error95"]);
        C = [C; row];                                                   %#ok<AGROW>
    end
end
end
