function saveRunInfo(file, cfg)
%SAVERUNINFO いつ・どの版で・どの設定で計算したかを JSON に残す
%   あとで「この図は、どの設定で作ったのか」をたどれるようにする。
%
% ずんだもんmatlab研究室 4本目「Simulinkってなに？」（説明用の例）
arguments
    file (1,1) string
    cfg (1,1) struct
end

simulinkVersion = ver("simulink");
info.date     = string(datetime("now", Format="yyyy-MM-dd HH:mm:ss"));
info.matlab   = string(version);
info.simulink = string(simulinkVersion.Version) + " " + simulinkVersion.Release;
info.settings = cfg;

fid = fopen(file, "w", "n", "UTF-8");
if fid < 0
    error("saveRunInfo:cannotOpen", "%s に書けません。", file)
end
closeFile = onCleanup(@() fclose(fid));
fprintf(fid, "%s\n", jsonencode(info, PrettyPrint=true));
end
