# ずんだもんmatlab研究室 35本目（研究実践編 #1）「DCモーターの速度制御を要求仕様から論文の図まで」

動画で使ったコードとデータです（説明用の例）。このフォルダーを MATLAB の現在のフォルダーにして使います。

## フォルダー

- `data/` 測ったデータ（説明用に作ったもの。書きかえない）
- `models/` Simulink のモデルを置く所。`motor_v1.slx`・`motor_v2.slx`・`speed_pi.slx` は入っていないので、
  動画とコードのページを見て組み立て、ここに保存する。
  `motor_rk4.m`・`speed_pi_rk4.m` は、同じ式を RK4 で解く関数（Simulink がなくても動く）
- `results/` 図と表（`main`・`main_nosim` が作る）

## 動かし方

- Simulink のモデルを作ったら：`main`（動画と同じ流れ。s1〜s6 を順に動かす）
- Simulink がないとき・GNU Octave：`main_nosim`（ファイル名に `_nosim` がついた版を順に動かす）

## データ

時刻 t [s]、電圧 V [V]、電流 i [A]、回転の速さ w [rad/s]。どれも 1 ms ごとの記録。

- `locked.csv` 拘束試験（V, i）
- `step_03V.csv`〜`step_12V.csv` 電圧一定の試験（t, V, i, w）
- `coast.csv` 惰性試験。0.5 秒で電源を切り離す（t, i, w）
- `val.csv` 確かめ用の試験。モデルを作るのには使わない（t, V, i, w）

R = 2 Ω、L = 1 mH、K = 0.03、J = 2e-5、b = 4e-6、クーロン摩擦 Tf = 1e-3 のモデルを解いて、
速さに標準偏差 0.5 rad/s、電流に 5 mA の乱数を足して作った。

## ソフト

MATLAB と Simulink（`main`）。`main_nosim` は GNU Octave 11.3 で動くことを確かめた。
MATLAB および Simulink は The MathWorks, Inc. の登録商標です。
