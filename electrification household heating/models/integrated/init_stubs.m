function stubData = init_stubs(profile, opts)
%init_stubs - Load weather and thermostat schedule stubs for simulation
%   STUBDATA = init_stubs() loads the 24-hour typical winter day weather
%   profile (T_amb, Q_solar, Q_int) and thermostat schedule (T_set: 21 degC
%   from 06:00-22:00, 17 degC overnight) as timeseries objects and assigns
%   them to the MATLAB base workspace for Simulink From Workspace blocks.
%
%   STUBDATA = init_stubs(PROFILE) selects "daily" (86400 s) or "annual"
%   (31536000 s). Regenerates CSV files automatically if missing.
%
%   See also generate_weather_profiles, check_interface, compute_kpis.

arguments
    profile (1,1) string {mustBeMember(profile, ["daily", "annual"])} = "daily"
    opts.AssignToBase (1,1) logical = true
    opts.DaySetpoint_degC (1,1) double = 21.0
    opts.NightSetpoint_degC (1,1) double = 17.0
end

here = fileparts(mfilename("fullpath"));
rootDir = fullfile(here, "..", "..");
analysisDir = fullfile(rootDir, "analysis");
dataDir = fullfile(rootDir, "data");

addpath(analysisDir);

if profile == "daily"
    csvPath = fullfile(dataDir, "weather_winter_day.csv");
else
    csvPath = fullfile(dataDir, "weather_annual.csv");
end

if ~isfile(csvPath)
    generate_weather_profiles(dataDir);
end

tbl = readtable(csvPath);
t = tbl.time_s;
hourOfDay = mod(t / 3600, 24);

T_set_val = opts.NightSetpoint_degC * ones(size(t));
isDay = hourOfDay >= 6 & hourOfDay < 22;
T_set_val(isDay) = opts.DaySetpoint_degC;

stubData.profile = profile;
stubData.stop_time_s = t(end);
stubData.T_amb_ts = timeseries(tbl.T_amb_degC, t, "Name", "T_amb");
stubData.Q_solar_ts = timeseries(tbl.Q_solar_W, t, "Name", "Q_solar");
stubData.Q_int_ts = timeseries(tbl.Q_int_W, t, "Name", "Q_int");
stubData.T_set_ts = timeseries(T_set_val, t, "Name", "T_set");

% Reference dummy parameters for standalone testing
stubData.UA_dummy_W_per_K = 150.0;
stubData.C_dummy_J_per_K = 1.5e7;
stubData.T_init_degC = 18.0;
stubData.P_heater_nom_W = 4000.0;
stubData.hyst_band_K = 0.5;

if opts.AssignToBase
    assignin("base", "stubData", stubData);
    assignin("base", "T_amb_ts", stubData.T_amb_ts);
    assignin("base", "Q_solar_ts", stubData.Q_solar_ts);
    assignin("base", "Q_int_ts", stubData.Q_int_ts);
    assignin("base", "T_set_ts", stubData.T_set_ts);
end
end
