% motor_params_v2.m：motor_v2 で使う数（説明用の例）
% ずんだもんmatlab研究室 35本目（研究実践編 #1）「DCモーターの速度制御を要求仕様から論文の図まで」
% R と K は s2_identify_nosim.m、p と J2 は s3_validate_nosim.m で求めた変数をそのまま使う
L = 1.0e-3;   % カタログの値 [H]
b = p(1);     % 粘性摩擦（polyfit の傾き）
Tf = p(2);    % クーロン摩擦（polyfit の切片）
J = J2;       % 惰性試験から
