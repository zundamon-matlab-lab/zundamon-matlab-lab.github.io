% 秒で並んだ時刻を「何分何秒」に直す（説明用の例）
% ずんだもんmatlab研究室 33本目「mod と floor で時刻を分ける」
t = [45 90 135 200];      % 時刻 [s]（整数の秒）
m = floor(t / 60);        % 分
s = mod(t, 60);           % 残りの秒
for i = 1:numel(t)
    fprintf('%d分%02d秒\n', m(i), s(i));
end
