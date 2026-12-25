% つまずきやすい所を試す：Fs の確かめ方・次数が大きすぎるとき・NaN があるとき（説明用の例）
% ずんだもんmatlab研究室 36本目「測定データの50 Hzの電源ノイズを取り除く」
% Signal Processing Toolbox が要る。GNU Octave の signal パッケージでは確かめたが、MATLAB では確かめていない。
make_signal                     % t・s・x を作る
% butter(4, 20) はエラー。周波数はヘルツのままではなく、Fs/2 で割った 0〜1 の数で渡す
1/(t(2) - t(1))                 % Fs を時刻の間隔から確かめる → 1000
% 次数 12、カットオフ 5 Hz のローパスを、b と a の形で作ってかける
[b12, a12] = butter(12, 5/(Fs/2));
y12 = filter(b12, a12, x);
max(abs(y12))                   % とても大きな数になり、計算がこわれる
% 2 次ずつに分けた形（sos）にしてかける
[z, p, k] = butter(12, 5/(Fs/2));
sos = zp2sos(z, p, k);
ysos = sosfilt(sos, x);
max(abs(ysos))                  % こわれない
% NaN が 1 つあると、フィルターの結果に広がる
[b, a] = butter(4, 20/(Fs/2));
xn = x;  xn(500) = NaN;         % 500 点目を欠けにする
sum(isnan(filter(b, a, xn)))    % 500 点目から後ろが全部 NaN
try
    sum(isnan(filtfilt(b, a, xn)))   % 後ろからも計算するので、前にも広がる
catch err
    disp(err.message)           % NaN があるとエラーで止まる場合も、ここで表示して続ける
end
