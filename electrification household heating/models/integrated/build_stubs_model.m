function out = build_stubs_model(runVerification)
%build_stubs_model - Build and verify Simulink integrator stub harness
%   OUT = build_stubs_model() creates integrator_stubs_v0_1.slx in
%   models/integrated/ containing reusable Weather_Stub, Thermostat_Stub,
%   Dummy_House_Stub, Dummy_Heater_Stub, and signal logging (logsout) per
%   docs/02-interface-contract.md, then runs a 24-hour verification test.
%
%   See also init_stubs, check_interface, compute_kpis.

arguments
    runVerification (1,1) logical = true
end

here = fileparts(mfilename("fullpath"));
rootDir = fullfile(here, "..", "..");
addpath(fullfile(rootDir, "analysis"));
addpath(here);

stubData = init_stubs("daily", AssignToBase=true);
fprintf("Loaded daily weather & schedule stubs (%d s).\n", stubData.stop_time_s);

load_system("simulink");
fprintf("Simulink library loaded.\n");

mdl = "integrator_stubs_v0_1";
mdlPath = fullfile(here, mdl + ".slx");

if bdIsLoaded(mdl)
    close_system(mdl, 0);
end
if isfile(mdlPath)
    delete(mdlPath);
end
new_system(mdl);
load_system(mdl);

% Configure solver per docs/02-interface-contract.md & decision-log.md
set_param(mdl, ...
    "SolverType", "Variable-step", ...
    "Solver", "ode23t", ...
    "MaxStep", "60", ...
    "StopTime", num2str(stubData.stop_time_s), ...
    "SignalLogging", "on", ...
    "SignalLoggingName", "logsout", ...
    "InitFcn", "p=fileparts(get_param(bdroot,'FileName')); if ~isempty(p), addpath(p); end; init_stubs('daily');");

% 1. Weather & Internal Gains Stubs (From Workspace blocks)
add_block("simulink/Sources/From Workspace", mdl + "/Weather_T_amb", ...
    "VariableName", "T_amb_ts", "Position", [40, 60, 150, 90]);
add_block("simulink/Sources/From Workspace", mdl + "/Weather_Q_solar", ...
    "VariableName", "Q_solar_ts", "Position", [40, 120, 150, 150]);
add_block("simulink/Sources/From Workspace", mdl + "/Internal_Q_int", ...
    "VariableName", "Q_int_ts", "Position", [40, 180, 150, 210]);
add_block("simulink/Sources/From Workspace", mdl + "/Schedule_T_set", ...
    "VariableName", "T_set_ts", "Position", [40, 260, 150, 290]);

% 2. Dummy Heater + Hysteresis Thermostat Stub (for standalone house testing)
% Computes T_err = T_set - T_in; Relay turns on Q_heat = 4000 W (COP = 1)
add_block("simulink/Math Operations/Sum", mdl + "/Setpoint_Error", ...
    "Inputs", "+-", "Position", [220, 265, 250, 295]);
add_block("simulink/Discontinuities/Relay", mdl + "/Thermostat_Relay", ...
    "OnSwitchValue", "0.5", "OffSwitchValue", "-0.5", ...
    "OnOutputValue", "4000", "OffOutputValue", "0", ...
    "Position", [290, 265, 340, 295]);
add_block("simulink/Math Operations/Gain", mdl + "/Resistive_P_elec", ...
    "Gain", "1", "Position", [400, 320, 440, 350]);
add_block("simulink/Sources/Constant", mdl + "/Constant_COP", ...
    "Value", "1", "Position", [400, 380, 440, 410]);

% 3. Dummy Lumped House Stub (for standalone heater testing)
% C * dT_in/dt = Q_heat + Q_solar + Q_int - Q_loss, where Q_loss = UA*(T_in - T_amb)
add_block("simulink/Math Operations/Sum", mdl + "/DeltaT_Out", ...
    "Inputs", "+-", "Position", [430, 65, 460, 95]);
add_block("simulink/Math Operations/Gain", mdl + "/UA_Gain", ...
    "Gain", "150", "Position", [500, 65, 550, 95]);
add_block("simulink/Discontinuities/Saturation", mdl + "/NonNeg_Q_loss", ...
    "LowerLimit", "0", "UpperLimit", "inf", "Position", [580, 65, 620, 95]);

add_block("simulink/Math Operations/Sum", mdl + "/Net_Heat_Balance", ...
    "Inputs", "+++-", "Position", [660, 140, 695, 220]);
add_block("simulink/Math Operations/Gain", mdl + "/Inv_Thermal_Cap", ...
    "Gain", "1/1.5e7", "Position", [730, 165, 800, 195]);
add_block("simulink/Continuous/Integrator", mdl + "/Room_Temp_Integrator", ...
    "InitialCondition", "18", "Position", [835, 165, 875, 195]);

% Wire blocks
h_Tamb = add_line(mdl, "Weather_T_amb/1", "DeltaT_Out/2", "autorouting", "on");
h_Qsol = add_line(mdl, "Weather_Q_solar/1", "Net_Heat_Balance/2", "autorouting", "on");
h_Qint = add_line(mdl, "Internal_Q_int/1", "Net_Heat_Balance/3", "autorouting", "on");
h_Tset = add_line(mdl, "Schedule_T_set/1", "Setpoint_Error/1", "autorouting", "on");

add_line(mdl, "Setpoint_Error/1", "Thermostat_Relay/1", "autorouting", "on");
h_Qheat = add_line(mdl, "Thermostat_Relay/1", "Net_Heat_Balance/1", "autorouting", "on");
add_line(mdl, "Thermostat_Relay/1", "Resistive_P_elec/1", "autorouting", "on");

add_line(mdl, "DeltaT_Out/1", "UA_Gain/1", "autorouting", "on");
add_line(mdl, "UA_Gain/1", "NonNeg_Q_loss/1", "autorouting", "on");
h_Qloss = add_line(mdl, "NonNeg_Q_loss/1", "Net_Heat_Balance/4", "autorouting", "on");

add_line(mdl, "Net_Heat_Balance/1", "Inv_Thermal_Cap/1", "autorouting", "on");
add_line(mdl, "Inv_Thermal_Cap/1", "Room_Temp_Integrator/1", "autorouting", "on");
h_Tin = add_line(mdl, "Room_Temp_Integrator/1", "DeltaT_Out/1", "autorouting", "on");
add_line(mdl, "Room_Temp_Integrator/1", "Setpoint_Error/2", "autorouting", "on");

% Terminators so P_elec and COP have clean destinations and logged lines
add_block("simulink/Sinks/Terminator", mdl + "/Term_P_elec", "Position", [520, 325, 540, 345]);
add_block("simulink/Sinks/Terminator", mdl + "/Term_COP", "Position", [520, 385, 540, 405]);
h_Pelec = add_line(mdl, "Resistive_P_elec/1", "Term_P_elec/1", "autorouting", "on");
h_COP = add_line(mdl, "Constant_COP/1", "Term_COP/1", "autorouting", "on");

% Enable signal logging with exact contract names
logLine(mdl, "Weather_T_amb", 1, h_Tamb, "T_amb");
logLine(mdl, "Weather_Q_solar", 1, h_Qsol, "Q_solar");
logLine(mdl, "Internal_Q_int", 1, h_Qint, "Q_int");
logLine(mdl, "Schedule_T_set", 1, h_Tset, "T_set");
logLine(mdl, "Thermostat_Relay", 1, h_Qheat, "Q_heat");
logLine(mdl, "Resistive_P_elec", 1, h_Pelec, "P_elec");
logLine(mdl, "Constant_COP", 1, h_COP, "COP");
logLine(mdl, "NonNeg_Q_loss", 1, h_Qloss, "Q_loss");
logLine(mdl, "Room_Temp_Integrator", 1, h_Tin, "T_in");

save_system(mdl, mdlPath);
fprintf("Saved Simulink stub harness: %s\n", mdlPath);

out = [];
if runVerification
    fprintf("Running 24h verification simulation...\n");
    out = sim(mdl);
    [ok, rep] = check_interface(out, Mode="integrated", ThrowOnError=true);
    fprintf("Interface check passed: %d (%d signals verified)\n", ...
        ok, numel(rep.available_signals));

    % Compute KPIs on uniform 60 s grid
    tGrid = (0:60:stubData.stop_time_s)';
    T_in = resampleSignal(out.logsout.get("T_in").Values, tGrid);
    T_set = resampleSignal(out.logsout.get("T_set").Values, tGrid);
    T_amb = resampleSignal(out.logsout.get("T_amb").Values, tGrid);
    P_elec = resampleSignal(out.logsout.get("P_elec").Values, tGrid);
    Q_heat = resampleSignal(out.logsout.get("Q_heat").Values, tGrid);

    kpis = compute_kpis(tGrid, T_in, T_set, P_elec, Q_heat);
    disp(kpis);

    valDir = fullfile(rootDir, "results", "validation");
    if ~isfolder(valDir)
        mkdir(valDir);
    end
    fig = figure("Visible", "off", "Position", [100, 100, 800, 520]);
    tiledlayout(2, 1, "TileSpacing", "compact");
    nexttile;
    plot(tGrid/3600, T_in, "LineWidth", 1.5); hold on;
    plot(tGrid/3600, T_set, "--", "LineWidth", 1.2);
    plot(tGrid/3600, T_amb, ":", "LineWidth", 1.2);
    ylabel("Temperature (°C)");
    title("Stub Verification (24h Winter Day)");
    legend("T\_in", "T\_set", "T\_amb", "Location", "best");
    grid on;

    nexttile;
    plot(tGrid/3600, P_elec/1000, "LineWidth", 1.3);
    xlabel("Time (hours)");
    ylabel("P\_elec (kW)");
    title(sprintf("E_{elec} = %.2f kWh | COP = %.2f | Comfort = %.1f%%", ...
        kpis.E_elec_kWh, kpis.COP_period, kpis.comfort_pct));
    grid on;

    print(fig, char(fullfile(valDir, "stubs_v01_verification.png")), "-dpng", "-r150");
    close(fig);
    fprintf("Saved verification plot to results/validation/stubs_v01_verification.png\n");
end

close_system(mdl, 0);
end

function logLine(mdl, blkName, portIdx, lineHandle, sigName)
set_param(lineHandle, "Name", sigName);
ph = get_param(mdl + "/" + blkName, "PortHandles");
set_param(ph.Outport(portIdx), "DataLogging", "on", ...
    "DataLoggingNameMode", "Custom", "DataLoggingName", sigName);
end

function y = resampleSignal(ts, tGrid)
t = ts.Time(:);
d = squeeze(ts.Data);
d = d(:);
if numel(t) == 1
    y = repmat(d, size(tGrid));
else
    y = interp1(t, double(d), tGrid, "previous", "extrap");
end
end
