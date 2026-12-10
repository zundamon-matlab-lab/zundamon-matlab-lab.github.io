% 最初の測定が欠けているときの、端の扱いの違い（説明用の例）
% ずんだもんmatlab研究室 15本目「測ったデータの欠け（NaN）の扱い」
% GNU Octave では、先に pkg load statistics を実行する（fillmissing のため）
t = 0:10;                       % 時間 [分]
x = [20.1 20.5 NaN 21.4 21.8 NaN NaN 23.0 23.5 23.9 24.2];   % 温度 [℃]
xe = x;
xe(1) = NaN;                    % 最初（0 分）も欠けていたことにする
ke = ~isnan(xe);
interp1(t(ke), xe(ke), t(1))    % 測れた時刻の外は NaN のまま（Octave では NA と表示）
a = fillmissing(xe, 'linear');                        % 指定しないと、端の外にも直線を延ばす
b = fillmissing(xe, 'linear', 'EndValues', 'none');   % 端は NaN のまま残す
a(1)
b(1)
