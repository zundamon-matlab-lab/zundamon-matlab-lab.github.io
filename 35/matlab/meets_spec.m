function ok = meets_spec(m, spec)
%MEETS_SPEC 評価の結果（step_metrics の構造体の配列）が、要求仕様を全部満たすか
%   届かなかった・戻らなかった（NaN）ときは、不合格になる。
%
% ずんだもんmatlab研究室 35本目「DCモーターの速度制御を要求仕様から論文の図まで」（説明用の例）
arguments
    m (:,1) struct
    spec (1,1) struct
end

ok = true(numel(m), 1);
for name = string(fieldnames(spec))'
    ok = ok & [m.(name)]' <= spec.(name);
end
end
