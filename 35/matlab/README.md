# ずんだもんmatlab研究室 35本目（研究実践編 #1）「DCモーターの速度制御を要求仕様から論文の図まで」

動画の研究の流れを、データから図と表まで一度に作り直せる形にしたものです（MATLAB 用・本格版。説明用の例）。

## 動かし方

このフォルダーを MATLAB の現在のフォルダーにして、`main` と打ちます。
Simulink のモデル（`motor_v1`・`motor_v2`・`speed_pi`）は、`models/` になければ、プログラムで組み立てます。
動画を見て自分で組み立てたモデルを同じ名前で `models/` に置くと、そちらを使います。

確かめ：`runtests("tests")`（自動テスト）

## フォルダー

- `main.m` 設定と全体の流れ。`s1_data.m`〜`s7_compare.m` を順に動かす
- `data/` 測ったデータ（説明用に作ったもの。書きかえない）
- `models/` モデルを組み立てる関数（`prepare_models`・`add_motor`・`build_motor`・`build_speed_pi`）と、
  同じ式を RK4 で解く関数（`motor_rk4`・`speed_pi_rk4`）。できた .slx もここに入る
- `set_solver.m` 計算のしかた（刻みの上限・許すずれ・ゼロクロッシング検出）をまとめて決める関数
- `results/` 図・表・モデルの図・使った設定（`main` が作る。前の結果は上書きする）
- `tests/` 自動テスト

## データ

時刻 t [s]、電圧 V [V]、電流 i [A]、回転の速さ w [rad/s]。どれも 1 ms ごとの記録。

- `locked.csv` 拘束試験（V, i）
- `step_03V.csv`〜`step_12V.csv` 電圧一定の試験（t, V, i, w）
- `coast.csv` 惰性試験。0.5 秒で電源を切り離す（t, i, w）
- `val.csv` 確かめ用の試験。モデルを作るのには使わない（t, V, i, w）

R = 2 Ω、L = 1 mH、K = 0.03、J = 2e-5、b = 4e-6、クーロン摩擦 Tf = 1e-3 のモデルを解いて、
速さに標準偏差 0.5 rad/s、電流に 5 mA の乱数を足して作った。

## クーロン摩擦と、ゼロクロッシング検出の設定

`motor_v2` の Coulomb and Viscous Friction ブロックは、速さの符号で摩擦の向きを決めます。
モーターが止まっていて、回す力が摩擦に負けている間は、速さが 0 の近くで細かく行き来するので、
Simulink の既定の設定（ゼロクロッシング検出のアルゴリズムが「非適応」）では、エラーで止まります。
このプログラムは `set_solver.m` で「適応」にしています。

## 必要なもの

MATLAB と Simulink（R2021a 以降）。ほかのツールボックスは使わない。
Simulink なしの版は、無料で試したい人向けの zip（`zundamon_35_octave`）にある。
MATLAB および Simulink は The MathWorks, Inc. の登録商標です。
