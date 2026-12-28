function out = build_house_v01(opts)
%build_house_v01 - Programmatically build single-zone lumped house v0.1
%   OUT = build_house_v01() creates models/house_thermal/house_v0_1.slx
%   containing a masked Simscape Thermal subsystem (House_Thermal_v0_1)
%   following docs/02-interface-contract.md, wrapped in a standalone
%   constant-T_amb test harness so sim('house_v0_1') runs out-of-the-box
%   from a fresh MATLAB session.
%
%   When executed on MATLAB releases newer than R2026a (e.g., R2026b), the
%   saved model is exported to R2026a format for cross-release team
%   compatibility unless ExportToR2026a=false.
%
%   See also init_house_v01, test_house_v01.

arguments
    opts.RunTest (1,1) logical = true
    opts.ExportToR2026a (1,1) logical = true
end

here = fileparts(mfilename("fullpath"));
addpath(here);

% Load baseline parameters into base workspace
init_house_v01(AssignToBase=true);

load_system("simulink");
load_system("fl_lib");
load_system("nesl_utility");

mdl = "house_v0_1";
mdlPath = fullfile(here, mdl + ".slx");

if bdIsLoaded(mdl)
    close_system(mdl, 0);
end
if isfile(mdlPath)
    delete(mdlPath);
end

new_system(mdl);
load_system(mdl);

% Solver & logging per docs/02-interface-contract.md and docs/decision-log.md
set_param(mdl, ...
    "SolverType", "Variable-step", ...
    "Solver", "ode23t", ...
    "MaxStep", "60", ...
    "StopTime", "86400", ...
    "SignalLogging", "on", ...
    "SignalLoggingName", "logsout", ...
    "InitFcn", "p=fileparts(get_param(bdroot,'FileName')); if ~isempty(p), addpath(p); end; init_house_v01();");

% =========================================================================
% 1. Create Masked Reusable Subsystem: House_Thermal_v0_1
% =========================================================================
sub = mdl + "/House_Thermal_v0_1";
add_block("simulink/Ports & Subsystems/Subsystem", sub, ...
    "Position", [360, 110, 560, 290]);

% Remove default Subsystem contents
Simulink.SubSystem.deleteContents(sub);

% External interface ports per docs/02-interface-contract.md
add_block("built-in/PMIOPort", sub + "/HeatIn", ...
    "Side", "Left", "Position", [30, 80, 60, 96]);
add_block("simulink/Sources/In1", sub + "/T_amb", ...
    "Port", "1", "Position", [30, 310, 60, 324]);
add_block("simulink/Sources/In1", sub + "/Q_solar", ...
    "Port", "2", "Position", [30, 145, 60, 159]);
add_block("simulink/Sources/In1", sub + "/Q_int", ...
    "Port", "3", "Position", [30, 225, 60, 239]);

add_block("simulink/Sinks/Out1", sub + "/T_in", ...
    "Port", "1", "Position", [780, 115, 810, 129]);
add_block("simulink/Sinks/Out1", sub + "/Q_loss", ...
    "Port", "2", "Position", [780, 250, 810, 264]);

% Simulink-PS converters (affine conversion ON for degC <-> K)
add_block("nesl_utility/Simulink-PS Converter", sub + "/SL_PS_Tamb", ...
    "Unit", "degC", "AffineConversion", "on", ...
    "Position", [120, 302, 160, 332]);
add_block("nesl_utility/Simulink-PS Converter", sub + "/SL_PS_Qsolar", ...
    "Unit", "W", "AffineConversion", "off", ...
    "Position", [120, 137, 160, 167]);
add_block("nesl_utility/Simulink-PS Converter", sub + "/SL_PS_Qint", ...
    "Unit", "W", "AffineConversion", "off", ...
    "Position", [120, 217, 160, 247]);

% Controlled heat flow sources for Q_solar and Q_int (positive A -> B into room)
add_block("fl_lib/Thermal/Thermal Sources/Controlled Heat Flow Rate Source", ...
    sub + "/Solar_Heat_Source", "Position", [220, 130, 265, 175]);
add_block("fl_lib/Thermal/Thermal Sources/Controlled Heat Flow Rate Source", ...
    sub + "/Internal_Heat_Source", "Position", [220, 210, 265, 255]);

% Controlled outdoor ambient temperature source (T_B - T_A = T_amb)
add_block("fl_lib/Thermal/Thermal Sources/Controlled Temperature Source", ...
    sub + "/Ambient_Temp_Source", "Position", [220, 295, 265, 340]);

% Thermal references inside subsystem
add_block("fl_lib/Thermal/Thermal Elements/Thermal Reference", ...
    sub + "/Thermal_Ref_Sources", "Position", [130, 380, 160, 410]);
add_block("fl_lib/Thermal/Thermal Elements/Thermal Reference", ...
    sub + "/Thermal_Ref_Sensor", "Position", [560, 185, 590, 215]);

% Lumped indoor Thermal Mass (C_thermal = mass * sp_heat, mass = 1 kg)
add_block("fl_lib/Thermal/Thermal Elements/Thermal Mass", ...
    sub + "/Indoor_Thermal_Mass", ...
    "mass", "1", "mass_unit", "kg", ...
    "sp_heat", "C_thermal", "sp_heat_unit", "J/(kg*K)", ...
    "T_specify", "on", "T_priority", "High", ...
    "T", "T_init", "T_unit", "degC", ...
    "Position", [375, 40, 425, 80]);

% Lumped envelope thermal resistance R = 1/UA via Convective Heat Transfer
% (area = 1 m^2, heat_tr_coeff = UA W/(m^2*K) => Q = UA * (T_in - T_amb))
add_block("fl_lib/Thermal/Thermal Elements/Convective Heat Transfer", ...
    sub + "/Envelope_UA", ...
    "area", "1", "area_unit", "m^2", ...
    "heat_tr_coeff", "UA", "heat_tr_coeff_unit", "W/(m^2*K)", ...
    "Position", [485, 290, 545, 330]);

% Sensors: Temperature Sensor (T_in) and Heat Flow Rate Sensor (Q_loss)
add_block("fl_lib/Thermal/Thermal Sensors/Temperature Sensor", ...
    sub + "/Room_Temp_Sensor", "Position", [550, 100, 600, 145]);
add_block("fl_lib/Thermal/Thermal Sensors/Heat Flow Rate Sensor", ...
    sub + "/Heat_Loss_Sensor", "Position", [390, 240, 440, 285]);

% PS-Simulink converters (affine conversion ON for K -> degC)
add_block("nesl_utility/PS-Simulink Converter", sub + "/PS_SL_Tin", ...
    "Unit", "degC", "AffineConversion", "on", ...
    "Position", [665, 107, 705, 137]);
add_block("nesl_utility/PS-Simulink Converter", sub + "/PS_SL_Qloss", ...
    "Unit", "W", "AffineConversion", "off", ...
    "Position", [665, 242, 705, 272]);

% Wire subsystem Simulink inputs -> SL-PS converters -> controlled sources
add_line(sub, "T_amb/1", "SL_PS_Tamb/1", "autorouting", "on");
add_line(sub, "Q_solar/1", "SL_PS_Qsolar/1", "autorouting", "on");
add_line(sub, "Q_int/1", "SL_PS_Qint/1", "autorouting", "on");

% Controlled source port mapping (from Simscape .ssc):
%   RConn1 = S (physical signal), RConn2 = A (thermal ref), LConn1 = B (thermal output)
add_line(sub, "SL_PS_Tamb/RConn1", "Ambient_Temp_Source/RConn1", "autorouting", "on");
add_line(sub, "SL_PS_Qsolar/RConn1", "Solar_Heat_Source/RConn1", "autorouting", "on");
add_line(sub, "SL_PS_Qint/RConn1", "Internal_Heat_Source/RConn1", "autorouting", "on");

% Reference terminals (RConn2 = Port A on controlled sources)
add_line(sub, "Thermal_Ref_Sources/LConn1", "Ambient_Temp_Source/RConn2", "autorouting", "on");
add_line(sub, "Thermal_Ref_Sources/LConn1", "Solar_Heat_Source/RConn2", "autorouting", "on");
add_line(sub, "Thermal_Ref_Sources/LConn1", "Internal_Heat_Source/RConn2", "autorouting", "on");

% Indoor air thermal node: connects HeatIn, Solar B (LConn1), Internal B (LConn1),
% Thermal Mass, Temperature Sensor A (LConn1), and Heat Loss Sensor A (LConn1)
add_line(sub, "HeatIn/RConn1", "Indoor_Thermal_Mass/LConn1", "autorouting", "on");
add_line(sub, "Solar_Heat_Source/LConn1", "Indoor_Thermal_Mass/LConn1", "autorouting", "on");
add_line(sub, "Internal_Heat_Source/LConn1", "Indoor_Thermal_Mass/LConn1", "autorouting", "on");
add_line(sub, "Room_Temp_Sensor/LConn1", "Indoor_Thermal_Mass/LConn1", "autorouting", "on");
add_line(sub, "Heat_Loss_Sensor/LConn1", "Indoor_Thermal_Mass/LConn1", "autorouting", "on");

% Heat loss path: Indoor -> Heat_Loss_Sensor (A->B: RConn2) -> Envelope_UA (A->B) -> Ambient B (LConn1)
add_line(sub, "Heat_Loss_Sensor/RConn2", "Envelope_UA/LConn1", "autorouting", "on");
add_line(sub, "Envelope_UA/RConn1", "Ambient_Temp_Source/LConn1", "autorouting", "on");

% Temperature sensor (LConn1 = A, RConn1 = B ref, RConn2 = T signal)
add_line(sub, "Room_Temp_Sensor/RConn1", "Thermal_Ref_Sensor/LConn1", "autorouting", "on");
add_line(sub, "Room_Temp_Sensor/RConn2", "PS_SL_Tin/LConn1", "autorouting", "on");

% Heat flow rate sensor (LConn1 = A, RConn1 = H signal, RConn2 = B)
add_line(sub, "Heat_Loss_Sensor/RConn1", "PS_SL_Qloss/LConn1", "autorouting", "on");
add_line(sub, "PS_SL_Tin/1", "T_in/1", "autorouting", "on");
add_line(sub, "PS_SL_Qloss/1", "Q_loss/1", "autorouting", "on");

% Create Subsystem Mask exposing required parameters
maskObj = Simulink.Mask.create(sub);
maskObj.Type = "House_Thermal_v0_1";
maskObj.Description = "Single-zone lumped RC thermal house model (Simscape Foundation Thermal) compliant with docs/02-interface-contract.md.";
maskObj.addParameter("Type", "edit", "Name", "floor_area_m2", ...
    "Prompt", "Floor area [m^2]:", "Value", "floor_area_m2");
maskObj.addParameter("Type", "edit", "Name", "ceiling_height_m", ...
    "Prompt", "Ceiling height [m]:", "Value", "ceiling_height_m");
maskObj.addParameter("Type", "edit", "Name", "UA", ...
    "Prompt", "Overall heat-loss coefficient UA [W/K]:", "Value", "UA_house");
maskObj.addParameter("Type", "edit", "Name", "C_thermal", ...
    "Prompt", "Lumped thermal capacitance C [J/K]:", "Value", "C_house");
maskObj.addParameter("Type", "edit", "Name", "T_init", ...
    "Prompt", "Initial indoor temperature T_init [degC]:", "Value", "T_init_house");

% =========================================================================
% 2. Top-Level Standalone Test Harness (Constant T_amb + Constant Q_heat)
% =========================================================================
add_block("simulink/Sources/Constant", mdl + "/Const_Q_heat", ...
    "Value", "Q_heat_const", "Position", [40, 115, 115, 145]);
add_block("nesl_utility/Simulink-PS Converter", mdl + "/SL_PS_Qheat", ...
    "Unit", "W", "AffineConversion", "off", ...
    "Position", [155, 115, 195, 145]);
add_block("fl_lib/Thermal/Thermal Sources/Controlled Heat Flow Rate Source", ...
    mdl + "/Test_Heater_Source", "Position", [240, 105, 285, 150]);
add_block("fl_lib/Thermal/Thermal Elements/Thermal Reference", ...
    mdl + "/Top_Thermal_Ref", "Position", [165, 50, 195, 80]);
add_block("nesl_utility/Solver Configuration", mdl + "/Solver_Configuration", ...
    "Position", [240, 45, 285, 75]);

add_block("simulink/Sources/Constant", mdl + "/Const_T_amb", ...
    "Value", "T_amb_const", "Position", [40, 185, 115, 215]);
add_block("simulink/Sources/Constant", mdl + "/Const_Q_solar", ...
    "Value", "Q_solar_const", "Position", [40, 235, 115, 265]);
add_block("simulink/Sources/Constant", mdl + "/Const_Q_int", ...
    "Value", "Q_int_const", "Position", [40, 285, 115, 315]);

add_block("simulink/Sinks/Scope", mdl + "/Scope_T_in", ...
    "Position", [680, 140, 710, 170]);
add_block("simulink/Sinks/Scope", mdl + "/Scope_Q_loss", ...
    "Position", [680, 230, 710, 260]);

% Wire top-level test harness (RConn1 = S, RConn2 = A ref, LConn1 = B -> HeatIn)
h_Qheat = add_line(mdl, "Const_Q_heat/1", "SL_PS_Qheat/1", "autorouting", "on");
add_line(mdl, "SL_PS_Qheat/RConn1", "Test_Heater_Source/RConn1", "autorouting", "on");
add_line(mdl, "Top_Thermal_Ref/LConn1", "Test_Heater_Source/RConn2", "autorouting", "on");
add_line(mdl, "Solver_Configuration/RConn1", "Test_Heater_Source/RConn2", "autorouting", "on");
add_line(mdl, "Test_Heater_Source/LConn1", "House_Thermal_v0_1/LConn1", "autorouting", "on");

h_Tamb = add_line(mdl, "Const_T_amb/1", "House_Thermal_v0_1/1", "autorouting", "on");
h_Qsol = add_line(mdl, "Const_Q_solar/1", "House_Thermal_v0_1/2", "autorouting", "on");
h_Qint = add_line(mdl, "Const_Q_int/1", "House_Thermal_v0_1/3", "autorouting", "on");

h_Tin = add_line(mdl, "House_Thermal_v0_1/1", "Scope_T_in/1", "autorouting", "on");
h_Qloss = add_line(mdl, "House_Thermal_v0_1/2", "Scope_Q_loss/1", "autorouting", "on");

% Enable signal logging with exact contract names
logLine(mdl, "Const_Q_heat", 1, h_Qheat, "Q_heat");
logLine(mdl, "Const_T_amb", 1, h_Tamb, "T_amb");
logLine(mdl, "Const_Q_solar", 1, h_Qsol, "Q_solar");
logLine(mdl, "Const_Q_int", 1, h_Qint, "Q_int");
logLine(mdl, "House_Thermal_v0_1", 1, h_Tin, "T_in");
logLine(mdl, "House_Thermal_v0_1", 2, h_Qloss, "Q_loss");

save_system(mdl, mdlPath);
fprintf("Built and saved model: %s\n", mdlPath);

% Export to R2026a if running on newer release (e.g., R2026b)
rel = version("-release");
if opts.ExportToR2026a && ~strcmpi(rel, "2026a")
    try
        tmpExport = fullfile(here, mdl + "_R2026a.slx");
        if isfile(tmpExport)
            delete(tmpExport);
        end
        Simulink.exportToVersion(mdl, char(tmpExport), "R2026a");
        close_system(mdl, 0);
        movefile(tmpExport, mdlPath, "f");
        fprintf("Exported %s to R2026a format (from R%s).\n", mdlPath, rel);
    catch ME
        warning("build_house_v01:ExportFailed", ...
            "Could not export to R2026a (%s); keeping native R%s file.", ...
            ME.message, rel);
        close_system(mdl, 0);
    end
else
    close_system(mdl, 0);
end

out = [];
if opts.RunTest
    out = test_house_v01();
end
end

function logLine(mdl, blkName, portIdx, lineHandle, sigName)
set_param(lineHandle, "Name", sigName);
ph = get_param(mdl + "/" + blkName, "PortHandles");
set_param(ph.Outport(portIdx), "DataLogging", "on", ...
    "DataLoggingNameMode", "Custom", "DataLoggingName", sigName);
end
