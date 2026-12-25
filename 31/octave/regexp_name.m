% regexp（正規表現）で、ファイル名から温度と回数を探す（説明用の例）
% ずんだもんmatlab研究室 31本目「ファイル名から条件を読む」
name = 'sample_25C_run1';
tok = regexp(name, '(\d+)C', 'tokens', 'once')   % {'25'}（数字が1つ以上並んだあとに C）
str2double(tok{1})                               % 25
% 落とし穴：マイナスや小数の温度
s2 = 'sample_-10.5C_run2';
regexp(s2, '(\d+)C', 'tokens', 'once')    % {'5'}（最後の「5C」だけを拾う）
regexp(s2, '_(\d+)C', 'tokens', 'once')   % 空（アンダーバーのすぐあとが数字ではない）
% 温度と回数をいっしょに読む（$ は名前の終わり）
pat = '_(\d+)C_run(\d+)$';
tok = regexp(name, pat, 'tokens', 'once')        % {'25'} {'1'}
T = str2double(tok{1})                           % 25
R = str2double(tok{2})                           % 1
% 見つからないと、空の答えになる
tok = regexp('blank_run1', pat, 'tokens', 'once')     % 空
isempty(tok)                                          % 1（空っぽ）
regexp('sample_25degC_run1', pat, 'tokens', 'once')   % 空（数字のすぐあとが C ではない）
% マイナスや小数の温度も読みたいとき
pat2 = '_(-?\d+(?:\.\d+)?)C_run(\d+)$';
tok = regexp(s2, pat2, 'tokens', 'once')         % {'-10.5'} {'2'}
str2double(tok)                                  % -10.5 2
