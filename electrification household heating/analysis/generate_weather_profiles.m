function files = generate_weather_profiles(outDir)
%generate_weather_profiles - Generate synthetic daily and annual weather
%   FILES = generate_weather_profiles() generates synthetic typical winter
%   day (24 h) and annual (8760 h) weather CSV files in the repository
%   data/ directory, following the baseline assumptions in
%   docs/decision-log.md and signal conventions in
%   docs/02-interface-contract.md.
%
%   FILES = generate_weather_profiles(OUTDIR) writes weather_winter_day.csv
%   and weather_annual.csv to OUTDIR and returns a struct with file paths.
%
%   See also init_stubs, check_interface, compute_kpis.

arguments
    outDir (1,1) string = fullfile(fileparts(mfilename("fullpath")), "..", "data")
end

if ~isfolder(outDir)
    mkdir(outDir);
end

% 1. Typical winter day (24 hours, 600 s = 10 min step)
% Temperate winter profile (e.g., UK winter day): mean 5 degC, +/- 3 degC
% Min 2 degC around 05:00, max 8 degC around 14:00.
dt_day = 600;
t_day = (0:dt_day:86400)';
hour_day = mod(t_day / 3600, 24);

T_amb_day = 5.0 - 3.0 * cos(2 * pi * (hour_day - 5.0) / 24);

% Daytime solar gain (08:00 to 16:00 winter daylight, peak 300 W)
Q_solar_day = zeros(size(t_day));
daylight = hour_day >= 8 & hour_day <= 16;
Q_solar_day(daylight) = 300 * sin(pi * (hour_day(daylight) - 8) / 8);

% Occupant & appliance internal heat gain (250 W active hours, 100 W night)
Q_int_day = 100 * ones(size(t_day));
active_day = (hour_day >= 6 & hour_day < 9) | (hour_day >= 17 & hour_day < 22);
Q_int_day(active_day) = 250;

T_day_tbl = table(t_day, round(T_amb_day, 3), round(Q_solar_day, 2), ...
    round(Q_int_day, 2), 'VariableNames', ...
    {'time_s', 'T_amb_degC', 'Q_solar_W', 'Q_int_W'});

files.daily = fullfile(outDir, "weather_winter_day.csv");
writetable(T_day_tbl, files.daily);

% 2. Annual meteorological profile (365 days = 8760 hours, 3600 s step)
% Day 0 = Jan 1 (mid-winter). Annual mean 11.5 degC, seasonal amplitude
% 6.5 degC (winter mean ~5 degC, summer mean ~18 degC), diurnal +/- 3 degC.
dt_yr = 3600;
t_yr = (0:dt_yr:(365 * 86400))';
day_of_year = t_yr / 86400;
hour_yr = mod(t_yr / 3600, 24);

T_seasonal = 11.5 - 6.5 * cos(2 * pi * (day_of_year - 15) / 365);
T_diurnal = -3.0 * cos(2 * pi * (hour_yr - 5.0) / 24);
T_amb_yr = T_seasonal + T_diurnal;

% Seasonal solar peak (300 W in winter up to 800 W in summer)
solar_peak = 550 - 250 * cos(2 * pi * (day_of_year - 15) / 365);
Q_solar_yr = zeros(size(t_yr));
daylight_yr = hour_yr >= 7 & hour_yr <= 17;
Q_solar_yr(daylight_yr) = solar_peak(daylight_yr) .* ...
    sin(pi * (hour_yr(daylight_yr) - 7) / 10);

Q_int_yr = 100 * ones(size(t_yr));
active_yr = (hour_yr >= 6 & hour_yr < 9) | (hour_yr >= 17 & hour_yr < 22);
Q_int_yr(active_yr) = 250;

T_yr_tbl = table(t_yr, round(T_amb_yr, 3), round(Q_solar_yr, 2), ...
    round(Q_int_yr, 2), 'VariableNames', ...
    {'time_s', 'T_amb_degC', 'Q_solar_W', 'Q_int_W'});

files.annual = fullfile(outDir, "weather_annual.csv");
writetable(T_yr_tbl, files.annual);
end
