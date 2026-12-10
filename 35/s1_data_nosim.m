% 測ったデータを読んで、形を確かめ、落ち着いた値を求める（説明用の例。readtable を使わない版で、GNU Octave でも動く）
% ずんだもんmatlab研究室 35本目（研究実践編 #1）「DCモーターの速度制御を要求仕様から論文の図まで」
% s1_data.m と同じ計算。readtable のかわりに read_csv（このフォルダーの関数）で読む
format shortG
% ---- 12 V のデータを読んで、形を確かめる ----
T = read_csv('data/step_12V.csv');
numel(T.t)                       % 行の数（601）。read_csv の答えは構造体なので height(T) のかわり
T.t(2) - T.t(1)                  % 時刻の間隔（0.001 秒）
all(diff(T.t) > 0)               % 時刻がずっと増えているか（1）
any(isnan(T.w))                  % 欠けがないか（0）
figure; plot(T.t, T.w)
xlabel('時間 [s]'); ylabel('回転の速さ [rad/s]')
figure; plot(T.t, T.i)
xlabel('時間 [s]'); ylabel('電流 [A]')
keep = T.t >= 0.4;               % 落ち着いた区間（0.4 秒から）
std(T.w(keep))                   % 測る道具のばらつきの目安（0.47）
mean(T.w(keep))                  % 落ち着いた速さ（394.25）
mean(T.i(keep))                  % 落ち着いた電流（0.0863）
% ---- 4つの電圧のデータをまとめて読む ----
Vs = [3 6 9 12];
iss = zeros(1, 4);  wss = zeros(1, 4);
figure
for k = 1:4
    fn = sprintf('data/step_%02dV.csv', Vs(k));
    Tk = read_csv(fn);
    keep = Tk.t >= 0.4;
    iss(k) = mean(Tk.i(keep));
    wss(k) = mean(Tk.w(keep));
    plot(Tk.t, Tk.w); hold on
end
hold off
legend('3 V', '6 V', '9 V', '12 V')
xlabel('時間 [s]'); ylabel('回転の速さ [rad/s]')
wss                              % 96.867  195.99  295.14  394.25
iss                              % 0.046533  0.059434  0.073235  0.086341
% ---- 惰性試験のデータ（0.5 秒で電源を切り離す） ----
C = read_csv('data/coast.csv');
figure; plot(C.t, C.w)
xlabel('時間 [s]'); ylabel('回転の速さ [rad/s]')
