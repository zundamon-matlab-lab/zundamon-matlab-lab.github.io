% 試料を強い順に並べる（説明用の例）
% ずんだもんmatlab研究室 29本目「sort で並べ替える」
names = {'A', 'B', 'C', 'D', 'E'};
x = [312 287 345 298 330];   % 強さ [MPa]
T = [800 750 900 700 850];   % 焼いた温度 [℃]
[s, idx] = sort(x, 'descend');
for k = 1:3
    j = idx(k);
    fprintf('%d位：%s（%d MPa、%d ℃）\n', ...
            k, names{j}, x(j), T(j));
end
