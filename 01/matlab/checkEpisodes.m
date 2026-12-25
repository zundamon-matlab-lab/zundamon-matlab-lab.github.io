function E = checkEpisodes(file, installed)
%CHECKEPISODES 動画のコードが、この PC に入っている製品で動くかを表にする
%   E = checkEpisodes(file, installed)
%     file      回・題・使う製品・範囲（全部か一部か）を書いた CSV
%     installed 入っている製品の名前（文字列の並び）
%   E には、判定 ok（true/false）と、言葉にした status の列が足される。
%
% ずんだもんmatlab研究室 1本目「MATLABってそもそも何？」（説明用の例）
arguments
    file (1,1) string {mustBeFile}
    installed (:,1) string
end

opts = detectImportOptions(file, Encoding="UTF-8", TextType="string");
wanted = ["episode" "title" "product" "scope"];
missingColumns = setdiff(wanted, string(opts.VariableNames), "stable");
if ~isempty(missingColumns)
    error("checkEpisodes:missingColumn", "列がありません：%s", join(missingColumns, "、"))
end
opts = setvartype(opts, "episode", "double");
opts = setvartype(opts, wanted(2:4), "string");
E = readtable(file, opts);

E.ok = ismember(E.product, installed);   % まとめて比べると、答えも並びで返る
E.status = repmat("動かせる", height(E), 1);
part = ~E.ok & E.scope == "一部";
E.status(~E.ok) = E.product(~E.ok) + " が要る";
E.status(part)  = "一部だけ、" + E.status(part);
end
