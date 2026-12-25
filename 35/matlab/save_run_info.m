function save_run_info(file, cfg)
%SAVE_RUN_INFO いつ・どの版で・どの設定で計算したかを JSON に残す
%   動画の ver の記録（version.txt）に、設定も足したもの。
%
% ずんだもんmatlab研究室 35本目「DCモーターの速度制御を要求仕様から論文の図まで」（説明用の例）
arguments
    file (1,1) string
    cfg (1,1) struct
end

products = ver;
info.date     = string(datetime("now", Format="yyyy-MM-dd HH:mm:ss"));
info.products = string({products.Name}) + " " + string({products.Version}) + " " + string({products.Release});
info.settings = cfg;

fid = fopen(file, "w", "n", "UTF-8");
if fid < 0
    error("save_run_info:cannotOpen", "%s に書けません。", file)
end
closeFile = onCleanup(@() fclose(fid));
fprintf(fid, "%s\n", jsonencode(info, PrettyPrint=true));
end
