clc; clear; close all;

modelName = 'platoon_template';

%% === 自动清理旧模型 ===
if bdIsLoaded(modelName)
    close_system(modelName, 0);
end
if exist([modelName '.slx'], 'file')
    delete([modelName '.slx']);
end

%% === 创建空模型 ===
new_system(modelName);
open_system(modelName);

x0 = 30; % 初始间距
Ts = 0.1;

%% === 块布局参数 ===
xBase = 50;  yBase = 50; dx = 200; dy = 150;

%% === 添加三个车辆子系统 ===
for i = 1:3
    blkName = sprintf('%s/Vehicle%d', modelName, i);
    add_block('built-in/Subsystem', blkName, ...
        'Position', [xBase+(i-1)*dx yBase xBase+(i-1)*dx+100 yBase+80]);

    % 在每个车辆子系统中放置一个积分器 (a→v→x)
    open_system(blkName);
    add_block('simulink/Continuous/Integrator', [blkName '/Int_v'], ...
        'Position', [80 50 110 80], 'InitialCondition', '0');
    add_block('simulink/Continuous/Integrator', [blkName '/Int_x'], ...
        'Position', [160 50 190 80], 'InitialCondition', num2str((i-1)*x0));

    add_line(blkName, 'Int_v/1', 'Int_x/1');
    add_block('simulink/Sources/In1', [blkName '/a_in'], 'Position', [30 55 60 75]);
    add_block('simulink/Sinks/Out1', [blkName '/x_out'], 'Position', [210 55 240 75]);
    add_block('simulink/Sinks/Out1', [blkName '/v_out'], 'Position', [140 110 170 130]);


    add_line(blkName, 'a_in/1', 'Int_v/1');
    add_line(blkName, 'Int_v/1', 'v_out/1');
    add_line(blkName, 'Int_x/1', 'x_out/1');
    close_system(blkName);
end

%% === 添加两个 MPC 控制器（用于车辆2、3） ===
add_block('mpclib/MPC Controller', [modelName '/MPC1'], ...
    'Position', [xBase+dx+120 yBase+60 xBase+dx+180 yBase+120]);
add_block('mpclib/MPC Controller', [modelName '/MPC2'], ...
    'Position', [xBase+2*dx+120 yBase+60 xBase+2*dx+180 yBase+120]);

%% === 添加相对距离计算模块 ===
add_block('simulink/Math Operations/Subtract', [modelName '/Subtract12'], ...
    'Position', [xBase+dx-80 yBase+50 xBase+dx-50 yBase+70]);
add_block('simulink/Math Operations/Subtract', [modelName '/Subtract23'], ...
    'Position', [xBase+2*dx-80 yBase+50 xBase+2*dx-50 yBase+70]);

%% === 添加 To Workspace 块 ===
add_block('simulink/Sinks/To Workspace', [modelName '/ToW_Velocity'], ...
    'VariableName', 'vel_data', 'Position', [xBase+3*dx+50 yBase+20 xBase+3*dx+100 yBase+40]);
add_block('simulink/Sinks/To Workspace', [modelName '/ToW_Distance'], ...
    'VariableName', 'dist_data', 'Position', [xBase+3*dx+50 yBase+80 xBase+3*dx+100 yBase+100]);


%% === 保存并显示模型 ===
save_system(modelName);
disp('✅ 模型创建完成并保存为 platoon_template.slx');
