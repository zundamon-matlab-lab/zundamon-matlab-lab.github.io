%% s1：測ったデータを読んで、形を確かめ、落ち着いた値を求める（説明用の例）
% ずんだもんmatlab研究室 35本目（研究実践編 #1）「DCモーターの速度制御を要求仕様から論文の図まで」
% main.m から動かす。1つずつ動かすときは、main.m の「設定」を先に実行する
fprintf("\n---- s1 データ ----\n")
columns = ["t" "V" "i" "w"];
Vs = [3 6 9 12];                          % 電圧一定の試験の電圧 [V]
n  = numel(Vs);
stepData = cell(1, n);
[iss, wss] = deal(zeros(1, n));
for k = 1:n
    stepData{k} = read_experiment(sprintf("data/step_%02dV.csv", Vs(k)), columns);
    settled = stepData{k}.t >= 0.4;       % 落ち着いた区間（0.4 秒から）
    iss(k) = mean(stepData{k}.i(settled));
    wss(k) = mean(stepData{k}.w(settled));
end
A  = read_experiment("data/locked.csv", ["V" "i"], TimeColumn="");   % 拘束試験
C  = read_experiment("data/coast.csv", ["t" "i" "w"]);               % 惰性試験（0.5 秒で電源を切り離す）
Tv = read_experiment("data/val.csv", columns);                       % 確かめ用（モデルを作るのには使わない）

noise = std(stepData{n}.w(settled));      % 測る道具のばらつきの目安
fprintf("12 V の試験：%d 行、間隔 %.3f 秒、速さのばらつき %.2f rad/s\n", height(stepData{n}), stepData{n}.t(2) - stepData{n}.t(1), noise)
disp(table(Vs', iss', wss', VariableNames=["V" "i_A" "w_rad_s"]))
