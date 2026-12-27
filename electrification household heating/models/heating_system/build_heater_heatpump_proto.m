function build_heater_heatpump_proto()
%BUILD_HEATER_HEATPUMP_PROTO  Build Carnot-calibrated Simscape Thermal Heat Pump prototype.
%
%   Generates:
%     - heater_heatpump_proto.slx      (Simulink Library with masked Heater block)
%     - test_heater_heatpump_proto.slx (Standalone 24h winter RC house test harness)
%
%   Uses pure built-in Simulink + Simscape Thermal blocks (zero MATLAB Function
%   MEX compilation / slprj disk writes in Normal mode) with identical Contract v1.0
%   ports:
%     - Inputs : T_in [degC], T_set [degC], T_amb [degC]
%     - Outputs: Q_heat [W >= 0], P_elec [W >= 0], COP [-, 0 when P_elec <= 1e-3]
%     - Physical conserving port: HeatIn (no Solver Config / Thermal Ref in library)

thisDir = fileparts(mfilename('fullpath'));
libName = 'heater_heatpump_proto';
harName = 'test_heater_heatpump_proto';
libFile = fullfile(thisDir, [libName '.slx']);
harFile = fullfile(thisDir, [harName '.slx']);

if bdIsLoaded(harName), close_system(harName, 0); end
if bdIsLoaded(libName), close_system(libName, 0); end

load_system('simulink');
load_system('fl_lib');
load_system('nesl_utility');

pTempSrc     = 'fl_lib/Thermal/Thermal Sources/Temperature Source';
pCtrlTempSrc = sprintf('fl_lib/Thermal/Thermal Sources/Controlled\nTemperature Source');
pCtrlQSrc    = sprintf('fl_lib/Thermal/Thermal Sources/Controlled Heat Flow\nRate Source');
pQSens       = sprintf('fl_lib/Thermal/Thermal Sensors/Heat Flow Rate\nSensor');
pTSens       = 'fl_lib/Thermal/Thermal Sensors/Temperature Sensor';
pMass        = 'fl_lib/Thermal/Thermal Elements/Thermal Mass';
pCond        = sprintf('fl_lib/Thermal/Thermal Elements/Conductive Heat\nTransfer');
pThermRef    = 'fl_lib/Thermal/Thermal Elements/Thermal Reference';
pSL2PS       = sprintf('nesl_utility/Simulink-PS\nConverter');
pPS2SL       = sprintf('nesl_utility/PS-Simulink\nConverter');
pSolverCfg   = sprintf('nesl_utility/Solver\nConfiguration');
pConnPort    = 'nesl_utility/Connection Port';

%% ========================================================================
%  1. BUILD REUSABLE LIBRARY: heater_heatpump_proto.slx
%  ========================================================================
new_system(libName, 'Library');
set_param(libName, 'Lock', 'off');

sub = [libName '/Heater'];
add_block('simulink/Ports & Subsystems/Subsystem', sub, 'Position', [100 80 300 245]);
Simulink.SubSystem.deleteContents(sub);

% --- Contract Inputs (1: T_in, 2: T_set, 3: T_amb) ---
add_block('simulink/Sources/In1', [sub '/T_in'],  'Port', '1', 'Position', [40 103 70 117]);
add_block('simulink/Sources/In1', [sub '/T_set'], 'Port', '2', 'Position', [40  53 70  67]);
add_block('simulink/Sources/In1', [sub '/T_amb'], 'Port', '3', 'Position', [40 243 70 257]);

% --- Hysteresis Thermostat -> Thermal Demand Q_cmd [W >= 0] ---
add_block('simulink/Math Operations/Sum', [sub '/Err_Sum'], ...
    'Inputs', '+-', 'Position', [115 50 140 90]);
add_line(sub, 'T_set/1', 'Err_Sum/1', 'autorouting', 'on');
add_line(sub, 'T_in/1',  'Err_Sum/2', 'autorouting', 'on');

add_block('simulink/Discontinuities/Relay', [sub '/Thermostat'], ...
    'OnSwitchValue', 'dT_hyst/2', ...
    'OffSwitchValue', '-dT_hyst/2', ...
    'OnOutputValue', '1', ...
    'OffOutputValue', '0', ...
    'Position', [170 55 205 85]);
add_line(sub, 'Err_Sum/1', 'Thermostat/1', 'autorouting', 'on');

add_block('simulink/Math Operations/Gain', [sub '/RatedCapacity'], ...
    'Gain', 'Q_nom', 'Position', [235 52 290 88]);
add_line(sub, 'Thermostat/1', 'RatedCapacity/1', 'autorouting', 'on');

add_block('simulink/Discontinuities/Saturation', [sub '/NonNeg_Qcmd'], ...
    'LowerLimit', '0', 'UpperLimit', 'inf', 'Position', [320 55 350 85]);
add_line(sub, 'RatedCapacity/1', 'NonNeg_Qcmd/1', 'autorouting', 'on');

% --- Carnot-Calibrated COP(T_amb, T_in) using pure Simulink Math Blocks ---
% T_cond_K = T_in + (273.15 + dT_pinch_cond)
add_block('simulink/Sources/Constant', [sub '/Cond_Offset_K'], ...
    'Value', '273.15 + dT_pinch_cond', 'Position', [95 145 165 165]);
add_block('simulink/Math Operations/Sum', [sub '/T_cond_K'], ...
    'Inputs', '++', 'Position', [195 120 220 160]);
add_line(sub, 'T_in/1',          'T_cond_K/1', 'autorouting', 'on');
add_line(sub, 'Cond_Offset_K/1', 'T_cond_K/2', 'autorouting', 'on');

% T_evap_K = T_amb + (273.15 - dT_pinch_evap)
add_block('simulink/Sources/Constant', [sub '/Evap_Offset_K'], ...
    'Value', '273.15 - dT_pinch_evap', 'Position', [95 280 165 300]);
add_block('simulink/Math Operations/Sum', [sub '/T_evap_K'], ...
    'Inputs', '++', 'Position', [195 245 220 285]);
add_line(sub, 'T_amb/1',         'T_evap_K/1', 'autorouting', 'on');
add_line(sub, 'Evap_Offset_K/1', 'T_evap_K/2', 'autorouting', 'on');

% dT_lift = max(T_cond_K - T_evap_K, 5.0)
add_block('simulink/Math Operations/Sum', [sub '/Lift_Raw'], ...
    'Inputs', '+-', 'Position', [255 190 280 230]);
add_line(sub, 'T_cond_K/1', 'Lift_Raw/1', 'autorouting', 'on');
add_line(sub, 'T_evap_K/1', 'Lift_Raw/2', 'autorouting', 'on');

add_block('simulink/Sources/Constant', [sub '/Min_Lift_K'], ...
    'Value', '5.0', 'Position', [245 250 280 270]);
add_block('simulink/Math Operations/MinMax', [sub '/Safe_Lift'], ...
    'Function', 'max', 'Inputs', '2', 'Position', [310 200 345 240]);
add_line(sub, 'Lift_Raw/1',   'Safe_Lift/1', 'autorouting', 'on');
add_line(sub, 'Min_Lift_K/1', 'Safe_Lift/2', 'autorouting', 'on');

% COP_avail = clamp(eta_carnot * T_cond_K / Safe_Lift, COP_min, COP_max)
add_block('simulink/Math Operations/Divide', [sub '/Carnot_Ideal'], ...
    'Inputs', '*/', 'Position', [375 150 405 190]);
add_line(sub, 'T_cond_K/1',  'Carnot_Ideal/1', 'autorouting', 'on');
add_line(sub, 'Safe_Lift/1', 'Carnot_Ideal/2', 'autorouting', 'on');

add_block('simulink/Math Operations/Gain', [sub '/Eta_Carnot'], ...
    'Gain', 'eta_carnot', 'Position', [430 152 485 188]);
add_line(sub, 'Carnot_Ideal/1', 'Eta_Carnot/1', 'autorouting', 'on');

add_block('simulink/Discontinuities/Saturation', [sub '/COP_Clamp'], ...
    'LowerLimit', 'COP_min', 'UpperLimit', 'COP_max', 'Position', [510 155 540 185]);
add_line(sub, 'Eta_Carnot/1', 'COP_Clamp/1', 'autorouting', 'on');

% Electrical Power P_elec = Q_cmd / COP_avail [W >= 0]
add_block('simulink/Math Operations/Divide', [sub '/Elec_Power_Div'], ...
    'Inputs', '*/', 'Position', [575 62 605 98]);
add_line(sub, 'NonNeg_Qcmd/1', 'Elec_Power_Div/1', 'autorouting', 'on');
add_line(sub, 'COP_Clamp/1',   'Elec_Power_Div/2', 'autorouting', 'on');

% --- Simscape Heat Injection Path (Internal 20 degC reservoir -> Source -> Sensor -> HeatIn) ---
add_block(pSL2PS,    [sub '/Qcmd_to_PS'], 'Unit', 'W', 'Position', [410 245 445 275]);
add_line(sub, 'NonNeg_Qcmd/1', 'Qcmd_to_PS/1', 'autorouting', 'on');

add_block(pTempSrc,  [sub '/Internal_Back_Reservoir'], ...
    'temperature', '20', 'temperature_unit', 'degC', 'Position', [410 315 445 345]);
add_block(pCtrlQSrc, [sub '/Heat_Source'], 'Position', [490 250 535 305]);
add_block(pQSens,    [sub '/Q_Sensor'],    'Position', [575 250 620 305]);
add_block(pConnPort, [sub '/HeatIn'],      'Side', 'Right', 'Position', [680 255 710 275]);
add_block(pPS2SL,    [sub '/Q_to_SL'],     'Unit', 'W', 'Position', [660 315 695 345]);

phQcmd = get_param([sub '/Qcmd_to_PS'], 'PortHandles');
phBack = get_param([sub '/Internal_Back_Reservoir'], 'PortHandles');
phQSrc = get_param([sub '/Heat_Source'], 'PortHandles');
phQSen = get_param([sub '/Q_Sensor'], 'PortHandles');
phPort = get_param([sub '/HeatIn'], 'PortHandles');
phQ2SL = get_param([sub '/Q_to_SL'], 'PortHandles');

hPortInner = [phPort.LConn, phPort.RConn];
hBackPort  = [phBack.LConn, phBack.RConn];
connect_ps_and_thermal(sub, phQcmd.RConn(1), hBackPort(1), phQSrc.RConn);
add_line(sub, phQSrc.LConn(1), phQSen.LConn(1), 'autorouting', 'on');
connect_ps_and_thermal(sub, phQ2SL.LConn(1), hPortInner(1), phQSen.RConn);

% --- Safe COP Output: Switch(P_elec > 1e-3) ? Q_heat / max(P_elec, 1e-3) : 0 ---
add_block('simulink/Sources/Constant', [sub '/Eps_Const'], ...
    'Value', '1e-3', 'Position', [635 20 670 40]);
add_block('simulink/Math Operations/MinMax', [sub '/Safe_Denom'], ...
    'Function', 'max', 'Inputs', '2', 'Position', [695 27 730 63]);
add_line(sub, 'Eps_Const/1',      'Safe_Denom/1', 'autorouting', 'on');
add_line(sub, 'Elec_Power_Div/1', 'Safe_Denom/2', 'autorouting', 'on');

add_block('simulink/Math Operations/Divide', [sub '/COP_Out_Div'], ...
    'Inputs', '*/', 'Position', [755 122 785 158]);
add_line(sub, 'Q_to_SL/1',    'COP_Out_Div/1', 'autorouting', 'on');
add_line(sub, 'Safe_Denom/1', 'COP_Out_Div/2', 'autorouting', 'on');

add_block('simulink/Sources/Constant', [sub '/Zero_Const'], ...
    'Value', '0', 'Position', [755 185 785 205]);
add_block('simulink/Signal Routing/Switch', [sub '/COP_Switch'], ...
    'Criteria', 'u2 > Threshold', 'Threshold', '1e-3', 'Position', [820 130 855 180]);
add_line(sub, 'COP_Out_Div/1',    'COP_Switch/1', 'autorouting', 'on');
add_line(sub, 'Elec_Power_Div/1', 'COP_Switch/2', 'autorouting', 'on');
add_line(sub, 'Zero_Const/1',     'COP_Switch/3', 'autorouting', 'on');

% --- Contract Outputs (1: Q_heat, 2: P_elec, 3: COP) ---
add_block('simulink/Sinks/Out1', [sub '/Q_heat'], 'Port', '1', 'Position', [900 323 930 337]);
add_block('simulink/Sinks/Out1', [sub '/P_elec'], 'Port', '2', 'Position', [900  73 930  87]);
add_block('simulink/Sinks/Out1', [sub '/COP'],    'Port', '3', 'Position', [900 148 930 162]);

add_line(sub, 'Q_to_SL/1',        'Q_heat/1', 'autorouting', 'on');
add_line(sub, 'Elec_Power_Div/1', 'P_elec/1', 'autorouting', 'on');
add_line(sub, 'COP_Switch/1',     'COP/1',    'autorouting', 'on');

% --- Create Subsystem Mask ---
msk = Simulink.Mask.create(sub);
msk.Type = 'Air-Source Heat Pump Prototype (Carnot-Calibrated)';
msk.Description = 'Heating-mode Air-Source Heat Pump in Simscape Thermal with Carnot-calibrated COP(T_amb, T_in) and hysteresis control.';
msk.Display = sprintf('disp(''Heat Pump Proto\\nCarnot ASHP'');');
msk.addParameter('Type', 'edit', 'Name', 'Q_nom', ...
    'Prompt', 'Nominal heating capacity [W]', 'Value', '6000');
msk.addParameter('Type', 'edit', 'Name', 'dT_hyst', ...
    'Prompt', 'Thermostat hysteresis deadband [K]', 'Value', '1.0');
msk.addParameter('Type', 'edit', 'Name', 'eta_carnot', ...
    'Prompt', 'Carnot efficiency factor [-]', 'Value', '0.45');
msk.addParameter('Type', 'edit', 'Name', 'dT_pinch_cond', ...
    'Prompt', 'Condenser approach dT above T_in [K]', 'Value', '15');
msk.addParameter('Type', 'edit', 'Name', 'dT_pinch_evap', ...
    'Prompt', 'Evaporator approach dT below T_amb [K]', 'Value', '5');
msk.addParameter('Type', 'edit', 'Name', 'COP_min', ...
    'Prompt', 'Minimum physical COP clamp [-]', 'Value', '1.5');
msk.addParameter('Type', 'edit', 'Name', 'COP_max', ...
    'Prompt', 'Maximum physical COP clamp [-]', 'Value', '5.5');

save_system(libName, libFile);

%% ========================================================================
%  2. BUILD STANDALONE 24H TEST HARNESS: test_heater_heatpump_proto.slx
%  ========================================================================
new_system(harName);
set_param(harName, ...
    'StopTime', '86400', ...
    'SolverType', 'Variable-step', ...
    'Solver', 'ode23t', ...
    'MaxStep', '60', ...
    'RelTol', '1e-4', ...
    'SimulationMode', 'normal', ...
    'SignalLogging', 'on', ...
    'SignalLoggingName', 'logsout', ...
    'ReturnWorkspaceOutputs', 'on');

add_block('simulink/Sources/Sine Wave', [harName '/T_amb_Profile'], ...
    'SineType', 'Time based', ...
    'Amplitude', '4', ...
    'Bias', '2', ...
    'Frequency', '2*pi/86400', ...
    'Phase', '-5*pi/6', ...
    'Position', [40 190 80 230]);

add_block('simulink/Sources/Step', [harName '/Step_Morning'], ...
    'Time', '7*3600', 'Before', '17', 'After', '21', 'Position', [40 95 75 125]);
add_block('simulink/Sources/Step', [harName '/Step_Night'], ...
    'Time', '22*3600', 'Before', '0', 'After', '-4', 'Position', [40 140 75 170]);
add_block('simulink/Math Operations/Sum', [harName '/T_set_Schedule'], ...
    'Inputs', '++', 'Position', [110 110 135 145]);
add_line(harName, 'Step_Morning/1', 'T_set_Schedule/1', 'autorouting', 'on');
add_line(harName, 'Step_Night/1',   'T_set_Schedule/2', 'autorouting', 'on');

add_block([libName '/Heater'], [harName '/Heater'], 'Position', [230 85 380 225]);

add_block(pThermRef,    [harName '/Thermal_Ref'],    'Position', [470 340 500 370]);
add_block(pSolverCfg,   [harName '/Solver_Cfg'],     'Position', [390 340 435 370]);
add_block(pSL2PS,       [harName '/Tamb_to_PS'],     'Unit', 'degC', 'AffineConversion', 'on', 'Position', [140 270 175 300]);
add_block(pCtrlTempSrc, [harName '/Outdoor_Source'], 'Position', [240 265 285 320]);
add_block(pCond,        [harName '/Wall_UA'], ...
    'area', '16', 'area_unit', 'm^2', ...
    'thickness', '0.1', 'thickness_unit', 'm', ...
    'th_cond', '1', 'th_cond_unit', 'W/(m*K)', ...
    'Position', [350 265 400 295]);
add_block(pMass,        [harName '/Room_Mass'], ...
    'mass', '12000', 'mass_unit', 'kg', ...
    'sp_heat', '1000', 'sp_heat_unit', 'J/(kg*K)', ...
    'T_specify', 'on', 'T_priority', 'High', 'T', '17', 'T_unit', 'degC', ...
    'Position', [470 215 510 255]);
add_block(pTSens,       [harName '/Room_TSensor'], 'Position', [545 140 590 195]);
add_block(pPS2SL,       [harName '/Tin_to_SL'],    'Unit', 'degC', 'AffineConversion', 'on', 'Position', [635 150 670 180]);

hLineTset = add_line(harName, 'T_set_Schedule/1', 'Heater/2', 'autorouting', 'on');
hLineTamb = add_line(harName, 'T_amb_Profile/1',  'Heater/3', 'autorouting', 'on');
add_line(harName, 'T_amb_Profile/1', 'Tamb_to_PS/1', 'autorouting', 'on');
hLineTin  = add_line(harName, 'Tin_to_SL/1',      'Heater/1', 'autorouting', 'on');

add_block('simulink/Sinks/Terminator', [harName '/Term_Q'],   'Position', [440  95 460 115]);
add_block('simulink/Sinks/Terminator', [harName '/Term_P'],   'Position', [440 135 460 155]);
add_block('simulink/Sinks/Terminator', [harName '/Term_COP'], 'Position', [440 175 460 195]);
hLineQ   = add_line(harName, 'Heater/1', 'Term_Q/1',   'autorouting', 'on');
hLineP   = add_line(harName, 'Heater/2', 'Term_P/1',   'autorouting', 'on');
hLineCOP = add_line(harName, 'Heater/3', 'Term_COP/1', 'autorouting', 'on');

enable_sig_log(hLineTin,  'T_in');
enable_sig_log(hLineTset, 'T_set');
enable_sig_log(hLineTamb, 'T_amb');
enable_sig_log(hLineQ,    'Q_heat');
enable_sig_log(hLineP,    'P_elec');
enable_sig_log(hLineCOP,  'COP');

phRef   = get_param([harName '/Thermal_Ref'],    'PortHandles');
phSlv   = get_param([harName '/Solver_Cfg'],     'PortHandles');
phAmbPS = get_param([harName '/Tamb_to_PS'],     'PortHandles');
phOutS  = get_param([harName '/Outdoor_Source'], 'PortHandles');
phWall  = get_param([harName '/Wall_UA'],        'PortHandles');
phMass  = get_param([harName '/Room_Mass'],      'PortHandles');
phHtr   = get_param([harName '/Heater'],         'PortHandles');
phTSen  = get_param([harName '/Room_TSensor'],   'PortHandles');
phTinSL = get_param([harName '/Tin_to_SL'],      'PortHandles');

hRefPort  = [phRef.LConn, phRef.RConn];
hSlvPort  = [phSlv.LConn, phSlv.RConn];
hMassPort = [phMass.LConn, phMass.RConn];
hHtrPort  = [phHtr.LConn, phHtr.RConn];

add_line(harName, hSlvPort(1), hRefPort(1), 'autorouting', 'on');
connect_ps_and_thermal(harName, phAmbPS.RConn(1), hRefPort(1), phOutS.RConn);
add_line(harName, phOutS.LConn(1), phWall.LConn(1), 'autorouting', 'on');

add_line(harName, phWall.RConn(1), hMassPort(1), 'autorouting', 'on');
add_line(harName, hHtrPort(1),     hMassPort(1), 'autorouting', 'on');
add_line(harName, phTSen.LConn(1), hMassPort(1), 'autorouting', 'on');

connect_ps_and_thermal(harName, phTinSL.LConn(1), hRefPort(1), phTSen.RConn);

save_system(harName, harFile);
fprintf('[BUILD] Saved %s and %s.\n', libFile, harFile);
end

function connect_ps_and_thermal(sys, psPort, thPort, twoPorts)
h1 = -1;
ok = false;
try
    h1 = add_line(sys, psPort, twoPorts(1), 'autorouting', 'on');
    ok = ishandle(h1) && strcmp(get_param(h1, 'Connected'), 'on');
catch
    ok = false;
end
if ok
    add_line(sys, thPort, twoPorts(2), 'autorouting', 'on');
else
    if ishandle(h1), delete_line(h1); end
    add_line(sys, psPort, twoPorts(2), 'autorouting', 'on');
    add_line(sys, thPort, twoPorts(1), 'autorouting', 'on');
end
end

function enable_sig_log(hLine, sigName)
srcPort = get_param(hLine, 'SrcPortHandle');
set_param(hLine, 'Name', sigName);
set_param(srcPort, 'DataLogging', 'on', 'DataLoggingNameMode', 'Custom', 'DataLoggingName', sigName);
end
