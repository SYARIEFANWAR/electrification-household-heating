function build_heater_v01()
%BUILD_HEATER_V01  Programmatically build M1 resistive heater library & test harness.
%
%   Generates:
%     - heater_v0_1.slx      (Simulink Library with masked Heater block)
%     - test_heater_v0_1.slx (Standalone 24h winter RC house test harness)
%
%   Strictly adheres to docs/02-interface-contract.md:
%     - Inputs : T_in [degC], T_set [degC], T_amb [degC]
%     - Outputs: Q_heat [W >= 0], P_elec [W >= 0], COP [-, 0 when P_elec <= 1e-3]
%     - Physical conserving port: HeatIn (no Solver Config / Thermal Ref in library)
%     - Solver : ode23t, MaxStep = 60 s, Normal mode, degC affine converters.

thisDir = fileparts(mfilename('fullpath'));
libName = 'heater_v0_1';
harName = 'test_heater_v0_1';
libFile = fullfile(thisDir, [libName '.slx']);
harFile = fullfile(thisDir, [harName '.slx']);

% Close if already loaded in memory
if bdIsLoaded(harName), close_system(harName, 0); end
if bdIsLoaded(libName), close_system(libName, 0); end

load_system('simulink');
load_system('fl_lib');
load_system('nesl_utility');

% Exact verified R2026a Simscape block paths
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
%  1. BUILD REUSABLE LIBRARY: heater_v0_1.slx
%  ========================================================================
new_system(libName, 'Library');
set_param(libName, 'Lock', 'off');

sub = [libName '/Heater'];
add_block('simulink/Ports & Subsystems/Subsystem', sub, 'Position', [100 80 280 240]);
Simulink.SubSystem.deleteContents(sub);

% --- Contract Inputs (1: T_in, 2: T_set, 3: T_amb) ---
add_block('simulink/Sources/In1', [sub '/T_in'],  'Port', '1', 'Position', [40  93  70 107]);
add_block('simulink/Sources/In1', [sub '/T_set'], 'Port', '2', 'Position', [40  53  70  67]);
add_block('simulink/Sources/In1', [sub '/T_amb'], 'Port', '3', 'Position', [40 163  70 177]);
add_block('simulink/Sinks/Terminator', [sub '/Term_Tamb'], 'Position', [115 160 135 180]);
add_line(sub, 'T_amb/1', 'Term_Tamb/1', 'autorouting', 'on');

% --- Hysteresis Thermostat & Electrical Power Command ---
add_block('simulink/Math Operations/Sum', [sub '/Err_Sum'], ...
    'Inputs', '+-', 'Position', [115 50 140 90]);
add_line(sub, 'T_set/1', 'Err_Sum/1', 'autorouting', 'on');
add_line(sub, 'T_in/1',  'Err_Sum/2', 'autorouting', 'on');

add_block('simulink/Discontinuities/Relay', [sub '/Thermostat'], ...
    'OnSwitchValue', 'dT_hyst/2', ...
    'OffSwitchValue', '-dT_hyst/2', ...
    'OnOutputValue', '1', ...
    'OffOutputValue', '0', ...
    'Position', [175 55 210 85]);
add_line(sub, 'Err_Sum/1', 'Thermostat/1', 'autorouting', 'on');

add_block('simulink/Math Operations/Gain', [sub '/NominalPower'], ...
    'Gain', 'P_nom', 'Position', [245 52 300 88]);
add_line(sub, 'Thermostat/1', 'NominalPower/1', 'autorouting', 'on');

add_block('simulink/Discontinuities/Saturation', [sub '/NonNeg_P'], ...
    'LowerLimit', '0', 'UpperLimit', 'inf', 'Position', [330 55 360 85]);
add_line(sub, 'NominalPower/1', 'NonNeg_P/1', 'autorouting', 'on');

% --- Simscape Heat Injection Path (Internal 20 degC reservoir -> Source -> Sensor -> HeatIn) ---
add_block(pSL2PS, [sub '/Qcmd_to_PS'], 'Unit', 'W', 'Position', [400 135 435 165]);
add_line(sub, 'NonNeg_P/1', 'Qcmd_to_PS/1', 'autorouting', 'on');

add_block(pTempSrc, [sub '/Internal_Back_Reservoir'], ...
    'temperature', '20', 'temperature_unit', 'degC', 'Position', [400 205 435 235]);
add_block(pCtrlQSrc, [sub '/Heat_Source'], 'Position', [480 140 525 195]);
add_block(pQSens,    [sub '/Q_Sensor'],    'Position', [570 140 615 195]);
add_block(pConnPort, [sub '/HeatIn'],      'Side', 'Right', 'Position', [675 145 705 165]);
add_block(pPS2SL,    [sub '/Q_to_SL'],     'Unit', 'W', 'Position', [655 205 690 235]);

% Connect Heat_Source ports cleanly (LConn(1)=B, RConn has S [PS] and A [Thermal])
phQcmd = get_param([sub '/Qcmd_to_PS'], 'PortHandles');
phBack = get_param([sub '/Internal_Back_Reservoir'], 'PortHandles');
phQSrc = get_param([sub '/Heat_Source'], 'PortHandles');
phQSen = get_param([sub '/Q_Sensor'], 'PortHandles');
phPort = get_param([sub '/HeatIn'], 'PortHandles');
phQ2SL = get_param([sub '/Q_to_SL'], 'PortHandles');

hPortInner = [phPort.LConn, phPort.RConn];
hBackPort  = [phBack.LConn, phBack.RConn];
connect_ps_and_thermal(sub, phQcmd.RConn(1), hBackPort(1), phQSrc.RConn);
% Positive heat flow A -> B: Heat_Source.B (LConn1) -> Q_Sensor.A (LConn1)
add_line(sub, phQSrc.LConn(1), phQSen.LConn(1), 'autorouting', 'on');
% Q_Sensor RConn has B [Thermal] -> HeatIn, and H [PS] -> Q_to_SL
connect_ps_and_thermal(sub, phQ2SL.LConn(1), hPortInner(1), phQSen.RConn);

% --- Safe COP Calculation: Switch(P_elec > 1e-3) ? Q_heat / max(P_elec, 1e-3) : 0 ---
add_block('simulink/Sources/Constant', [sub '/Eps_Const'], ...
    'Value', '1e-3', 'Position', [395 25 430 45]);
add_block('simulink/Math Operations/MinMax', [sub '/Safe_Denom'], ...
    'Function', 'max', 'Inputs', '2', 'Position', [465 27 500 63]);
add_line(sub, 'Eps_Const/1', 'Safe_Denom/1', 'autorouting', 'on');
add_line(sub, 'NonNeg_P/1',  'Safe_Denom/2', 'autorouting', 'on');

add_block('simulink/Math Operations/Divide', [sub '/COP_Div'], ...
    'Inputs', '*/', 'Position', [730 112 760 148]);
add_line(sub, 'Q_to_SL/1',    'COP_Div/1', 'autorouting', 'on');
add_line(sub, 'Safe_Denom/1', 'COP_Div/2', 'autorouting', 'on');

add_block('simulink/Sources/Constant', [sub '/Zero_Const'], ...
    'Value', '0', 'Position', [730 175 760 195]);
add_block('simulink/Signal Routing/Switch', [sub '/COP_Switch'], ...
    'Criteria', 'u2 > Threshold', 'Threshold', '1e-3', 'Position', [800 120 835 170]);
add_line(sub, 'COP_Div/1',    'COP_Switch/1', 'autorouting', 'on');
add_line(sub, 'NonNeg_P/1',   'COP_Switch/2', 'autorouting', 'on');
add_line(sub, 'Zero_Const/1', 'COP_Switch/3', 'autorouting', 'on');

% --- Contract Outputs (1: Q_heat, 2: P_elec, 3: COP) ---
add_block('simulink/Sinks/Out1', [sub '/Q_heat'], 'Port', '1', 'Position', [880 213 910 227]);
add_block('simulink/Sinks/Out1', [sub '/P_elec'], 'Port', '2', 'Position', [880  63 910  77]);
add_block('simulink/Sinks/Out1', [sub '/COP'],    'Port', '3', 'Position', [880 138 910 152]);

add_line(sub, 'Q_to_SL/1',    'Q_heat/1', 'autorouting', 'on');
add_line(sub, 'NonNeg_P/1',   'P_elec/1', 'autorouting', 'on');
add_line(sub, 'COP_Switch/1', 'COP/1',    'autorouting', 'on');

% --- Create Subsystem Mask ---
msk = Simulink.Mask.create(sub);
msk.Type = 'Resistive Heater (v0.1)';
msk.Description = 'M1 Baseline Resistive Heating System (COP = 1) with symmetric hysteresis control.';
msk.Display = sprintf('disp(''Resistive Heater\\nv0.1 (COP=1)'');');
msk.addParameter('Type', 'edit', 'Name', 'P_nom', ...
    'Prompt', 'Nominal heating power [W]', 'Value', '6000');
msk.addParameter('Type', 'edit', 'Name', 'dT_hyst', ...
    'Prompt', 'Thermostat hysteresis deadband [K]', 'Value', '1.0');

save_system(libName, libFile);

%% ========================================================================
%  2. BUILD STANDALONE 24H TEST HARNESS: test_heater_v0_1.slx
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

% --- Self-contained Winter T_amb(t): 2 - 4*cos(2*pi*(t-4h)/24h) degC ---
add_block('simulink/Sources/Sine Wave', [harName '/T_amb_Profile'], ...
    'SineType', 'Time based', ...
    'Amplitude', '4', ...
    'Bias', '2', ...
    'Frequency', '2*pi/86400', ...
    'Phase', '-5*pi/6', ...
    'Position', [40 190 80 230]);

% --- Self-contained Setpoint Schedule T_set(t): 21 degC (07:00-22:00), 17 degC night ---
add_block('simulink/Sources/Step', [harName '/Step_Morning'], ...
    'Time', '7*3600', 'Before', '17', 'After', '21', 'Position', [40 95 75 125]);
add_block('simulink/Sources/Step', [harName '/Step_Night'], ...
    'Time', '22*3600', 'Before', '0', 'After', '-4', 'Position', [40 140 75 170]);
add_block('simulink/Math Operations/Sum', [harName '/T_set_Schedule'], ...
    'Inputs', '++', 'Position', [110 110 135 145]);
add_line(harName, 'Step_Morning/1', 'T_set_Schedule/1', 'autorouting', 'on');
add_line(harName, 'Step_Night/1',   'T_set_Schedule/2', 'autorouting', 'on');

% --- Link Reusable Heater Block ---
add_block([libName '/Heater'], [harName '/Heater'], 'Position', [230 85 380 225]);

% --- 1R1C Dummy House (Simscape Thermal) + Solver Configuration + Thermal Reference ---
add_block(pThermRef,    [harName '/Thermal_Ref'],  'Position', [470 340 500 370]);
add_block(pSolverCfg,   [harName '/Solver_Cfg'],   'Position', [390 340 435 370]);
add_block(pSL2PS,       [harName '/Tamb_to_PS'],   'Unit', 'degC', 'AffineConversion', 'on', 'Position', [140 270 175 300]);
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

% --- Wire Simulink Control Signals ---
hLineTset = add_line(harName, 'T_set_Schedule/1', 'Heater/2', 'autorouting', 'on');
hLineTamb = add_line(harName, 'T_amb_Profile/1',  'Heater/3', 'autorouting', 'on');
add_line(harName, 'T_amb_Profile/1', 'Tamb_to_PS/1', 'autorouting', 'on');
hLineTin  = add_line(harName, 'Tin_to_SL/1',      'Heater/1', 'autorouting', 'on');

%Terminators for Heater Simulink outputs + Signal Logging
add_block('simulink/Sinks/Terminator', [harName '/Term_Q'],   'Position', [440  95 460 115]);
add_block('simulink/Sinks/Terminator', [harName '/Term_P'],   'Position', [440 135 460 155]);
add_block('simulink/Sinks/Terminator', [harName '/Term_COP'], 'Position', [440 175 460 195]);
hLineQ   = add_line(harName, 'Heater/1', 'Term_Q/1',   'autorouting', 'on');
hLineP   = add_line(harName, 'Heater/2', 'Term_P/1',   'autorouting', 'on');
hLineCOP = add_line(harName, 'Heater/3', 'Term_COP/1', 'autorouting', 'on');

% Enable exact contract signal logging names on out.logsout
enable_sig_log(hLineTin,  'T_in');
enable_sig_log(hLineTset, 'T_set');
enable_sig_log(hLineTamb, 'T_amb');
enable_sig_log(hLineQ,    'Q_heat');
enable_sig_log(hLineP,    'P_elec');
enable_sig_log(hLineCOP,  'COP');

% --- Wire Simscape Thermal Network ---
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

% Ground node: Thermal_Ref + Solver_Cfg
add_line(harName, hSlvPort(1), hRefPort(1), 'autorouting', 'on');
% Outdoor_Source: S [PS] <- Tamb_to_PS, A [Thermal] -> Thermal_Ref, B (LConn1) -> Wall_UA.LConn1
connect_ps_and_thermal(harName, phAmbPS.RConn(1), hRefPort(1), phOutS.RConn);
add_line(harName, phOutS.LConn(1), phWall.LConn(1), 'autorouting', 'on');

% Room node: Wall_UA.RConn1 + Room_Mass + Heater.HeatIn + Room_TSensor.A (LConn1)
add_line(harName, phWall.RConn(1), hMassPort(1), 'autorouting', 'on');
add_line(harName, hHtrPort(1),     hMassPort(1), 'autorouting', 'on');
add_line(harName, phTSen.LConn(1), hMassPort(1), 'autorouting', 'on');

% Room_TSensor RConn: B [Thermal] -> Thermal_Ref, T [PS] -> Tin_to_SL
connect_ps_and_thermal(harName, phTinSL.LConn(1), hRefPort(1), phTSen.RConn);

save_system(harName, harFile);
fprintf('[BUILD] Saved %s and %s.\n', libFile, harFile);
end

function connect_ps_and_thermal(sys, psPort, thPort, twoPorts)
%CONNECT_PS_AND_THERMAL  Connect a 1-PS + 1-Thermal port pair without guessing index order.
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
