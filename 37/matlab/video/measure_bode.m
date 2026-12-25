% 測ったデータ（sin で揺らした電圧と回転の速さ）から、ボード線図の点を読む（説明用の例）
% ずんだもんmatlab研究室 37本目「伝達関数とボード線図」
% Control System Toolbox が要る。GNU Octave の control パッケージでは確かめたが、MATLAB では確かめていない。
% data/meas_01.csv〜meas_08.csv：6 V のまわりで 1 V 揺らした電圧 u [V] と、回転の速さ y [rad/s]
% （1 ms ごとに 20 秒。モデルにばらつきを足して作った説明用のデータ）
ws = [0.5 1 2 5 10 20 50 100];    % 揺らした角周波数 [rad/s]（ファイルの番号の順）
gains = zeros(size(ws)); phs = gains;
for n = 1:numel(ws)
    D = readmatrix(sprintf('../data/meas_%02d.csv', n));   % 1 行目の t,u,y は見出し
    t = D(:, 1); u = D(:, 2); y = D(:, 3);
    k = t >= 5;                   % 落ち着いてから
    q = ws(n)*t(k);
    X = [sin(q) cos(q) ones(size(q))];
    pu = X \ u(k);                % 入力に sin と cos と一定の値を当てはめる
    py = X \ y(k);                % 出力にも同じ形を当てはめる
    gains(n) = hypot(py(1), py(2)) / hypot(pu(1), pu(2));   % 出力の振幅 ÷ 入力の振幅
    phs(n) = atan2d(py(2), py(1)) - atan2d(pu(2), pu(1));   % 出力の位相 − 入力の位相 [度]
end
% モデルのボード線図とくらべる
R = 1; L = 0.05; K = 0.1; J = 0.01; b = 0.01;
s = tf('s');
G = K/((L*s + R)*(J*s + b) + K^2);
[mag, phase] = bode(G, ws);
[ws' gains' squeeze(mag) phs' squeeze(phase)]   % 角周波数・測ったゲイン・モデル・測った位相・モデル
wl = logspace(-1, 3, 400);
[magl, phl] = bode(G, wl);
figure
subplot(2, 1, 1); semilogx(wl, 20*log10(squeeze(magl)), ws, 20*log10(gains), 'o')
ylabel('ゲイン [dB]'); legend('モデル', '測った点')
subplot(2, 1, 2); semilogx(wl, squeeze(phl), ws, phs, 'o')
ylabel('位相 [度]'); xlabel('角周波数 [rad/s]')
% 10 rad/s のデータ（5 番目のファイル）を描く
D = readmatrix('../data/meas_05.csv');
figure; plot(D(:, 1), D(:, 3))
xlabel('時間 [s]'); ylabel('回転の速さ [rad/s]')
