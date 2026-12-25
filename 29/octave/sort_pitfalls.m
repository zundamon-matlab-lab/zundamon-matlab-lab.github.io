% sort のつまずきやすい所（同じ値・NaN）と、一番だけなら max・min（説明用の例）
% ずんだもんmatlab研究室 29本目「sort で並べ替える」
[sz, iz] = sort([3 1 2 1])     % 同じ値（1 と 1）は元の順番のまま：iz = 2 4 3 1
names = {'A', 'B', 'C', 'D', 'E'};
T = [800 750 900 700 850];
y = [312 NaN 345 298 330];     % 試料 B が測れなかった
sort(y)                        % 小さい順では NaN が最後
sort(y, 'descend')             % 大きい順では NaN が最初
keep = ~isnan(y)               % NaN でない所が 1
y(keep)
names(keep)                    % 名前も温度も、同じ印で取り出す
T(keep)
% 一番だけなら max・min
x = [312 287 345 298 330];
[m, i] = max(x)                % 345、3番目（試料 C）
[m, i] = min(x)                % 287、2番目（試料 B）
