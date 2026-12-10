% RC 回路を周波数で見る：伝達関数とボード線図（説明用の例）
% ずんだもんmatlab研究室 39本目「分圧とRC回路」
% MATLAB は Control System Toolbox を使う。GNU Octave は先に pkg load control を実行する
R = 10e3;  C = 10e-6;
s = tf('s');
G = 1/(R*C*s + 1)                  % 1次遅れの伝達関数
fc = 1/(2*pi*R*C)                  % カットオフ周波数 1.59 Hz
figure; bode(G)                    % 横軸は rad/s（10 rad/s が 1.59 Hz）
f = [0.159 1.59 15.9];             % 調べる周波数 [Hz]
[mag, phase] = bode(G, 2*pi*f);    % bode には rad/s で渡す
mag = squeeze(mag)'                % 0.995・0.707・0.0996 倍
dB = 20*log10(mag)                 % -0.04・-3.0・-20 dB
