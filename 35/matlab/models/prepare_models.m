function prepare_models(rebuild)
%PREPARE_MODELS Simulink のモデル3つを用意する（models になければ組み立てる）
%   prepare_models(false) は、models フォルダーに motor_v1.slx・motor_v2.slx・speed_pi.slx があれば、
%   それを使い、ないものだけを組み立てて保存する。prepare_models(true) は、3つとも組み立て直して上書きする。
%   保存していない変更のあるモデルが開いているときは、変更を捨てずにエラーにする。
%
% ずんだもんmatlab研究室 35本目「DCモーターの速度制御を要求仕様から論文の図まで」（説明用の例）
arguments
    rebuild (1,1) logical = false
end

folder = fileparts(mfilename("fullpath"));
for name = ["motor_v1" "motor_v2" "speed_pi"]
    file = fullfile(folder, name + ".slx");
    if bdIsLoaded(name)
        if get_param(name, "Dirty") == "on"
            error("prepare_models:unsavedChanges", ...
                "モデル %s に、保存していない変更があります。保存するか、close_system(""%s"", 0) で閉じてください。", name, name)
        end
        close_system(name)
    end
    if isfile(file) && ~rebuild
        load_system(file)
        fprintf("モデル %s：models にあるものを使います。\n", name)
        continue
    end
    if isfile(file)
        delete(file)
    end
    switch name
        case "motor_v1", build_motor(name, false)      % 粘性摩擦だけ
        case "motor_v2", build_motor(name, true)       % クーロン摩擦も
        case "speed_pi", build_speed_pi(name)          % PI 制御
    end
    save_system(name, file)
    fprintf("モデル %s：組み立てて models に保存しました。\n", name)
end
end
