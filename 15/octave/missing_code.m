% 測定器の欠損コード（-999）を NaN にする（説明用の例）
% ずんだもんmatlab研究室 15本目「測ったデータの欠け（NaN）の扱い」
zRaw = int16([20 -999 22]);     % 読み込んだ元のデータ（整数の型の例）
z = double(zRaw);               % NaN を入れられる形（double）にする
z(z == -999) = NaN              % -999 と等しい所だけを NaN に
sum(isnan(z))                   % NaN の数
% 整数の型のままだと NaN を入れられない（0 になる）
zBad = zRaw;
zBad(zBad == -999) = NaN
