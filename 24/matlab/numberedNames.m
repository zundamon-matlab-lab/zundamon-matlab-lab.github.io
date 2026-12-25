function names = numberedNames(labels, options)
%NUMBEREDNAMES 番号のけたをそろえた、保存用のファイル名をまとめて作る
%   numberedNames(["A" "B" "C"]) は ["res_01_A.csv" "res_02_B.csv" "res_03_C.csv"]。
%   番号のけたは、いちばん大きい番号に合わせる（最低 2 けた）。
%   けたがそろっていると、名前の順に並べても番号の順になる。
%   ファイル名に使えない文字（/ : * ? など）と空白は - に直す。
%
% ずんだもんmatlab研究室 24本目「fprintf と sprintf」（説明用の例）
arguments
    labels string {mustBeNonempty}
    options.Prefix (1,1) string = "res"
    options.Extension (1,1) string = ".csv"
    options.Start (1,1) double {mustBeInteger, mustBeNonnegative} = 1
end

clean = regexprep(labels, "[\\/:*?""<>|\s]+", "-");
number = reshape(options.Start - 1 + (1:numel(labels)), size(labels));
digits = max(2, strlength(string(max(number(:)))));
names = strings(size(labels));
for k = 1:numel(labels)
    names(k) = sprintf("%s_%0*d_%s%s", options.Prefix, digits, number(k), clean(k), options.Extension);
end
end
