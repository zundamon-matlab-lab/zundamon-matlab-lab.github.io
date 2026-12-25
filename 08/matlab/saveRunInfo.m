function saveRunInfo(file, cfg, files)
%SAVERUNINFO いつ・どの版で・どの設定とデータで計算したかを JSON に残す
%   あとで「この図は、どの設定で作ったのか」をたどれるようにする。
%
% ずんだもんmatlab研究室 8本目「ファイルをまとめて処理」（説明用の例）
arguments
    file (1,1) string
    cfg (1,1) struct
    files struct
end

info.date     = string(datetime("now", Format="yyyy-MM-dd HH:mm:ss"));
info.matlab   = string(version);
info.settings = cfg;
info.data     = struct("name", {files.name}, "bytes", {files.bytes}, "modified", {files.date});

fid = fopen(file, "w", "n", "UTF-8");
if fid < 0
    error("saveRunInfo:cannotOpen", "%s に書けません。", file)
end
closeFile = onCleanup(@() fclose(fid));
fprintf(fid, "%s\n", jsonencode(info, PrettyPrint=true));
end
