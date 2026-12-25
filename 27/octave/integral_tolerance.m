% integral の許容誤差を変える：log x を 0 から 1 まで（説明用の例）
% ずんだもんmatlab研究室 27本目「式を integral で積分する」
format long
fun = @(x) log(x);             % 自然対数（0〜1 の面積はちょうど -1）
q1 = integral(fun, 0, 1)       % 既定（RelTol 1e-6・AbsTol 1e-10）
q2 = integral(fun, 0, 1, 'AbsTol', 1e-12, 'RelTol', 0)
format short
