function houseParams = init_house_v01(opts)
%init_house_v01 - Load baseline parameters for single-zone lumped house v0.1
%   HOUSEPARAMS = init_house_v01() loads the baseline reference house
%   parameters (100 m^2, 2.5 m ceiling height, single-zone lumped RC model)
%   and constant outdoor temperature standalone test inputs into the MATLAB
%   base workspace, following docs/decision-log.md and
%   docs/02-interface-contract.md.
%
%   See also build_house_v01, test_house_v01.

arguments
    opts.AssignToBase (1,1) logical = true
    opts.FloorArea_m2 (1,1) double {mustBePositive} = 100.0
    opts.CeilingHeight_m (1,1) double {mustBePositive} = 2.5
    opts.UA_W_per_K (1,1) double {mustBePositive} = 150.0
    opts.C_thermal_J_per_K (1,1) double {mustBePositive} = 1.5e7
    opts.T_init_degC (1,1) double = 18.0
    opts.T_amb_const_degC (1,1) double = 5.0
    opts.Q_heat_const_W (1,1) double = 2400.0
    opts.Q_solar_const_W (1,1) double = 0.0
    opts.Q_int_const_W (1,1) double = 0.0
end

houseParams.floor_area_m2 = opts.FloorArea_m2;
houseParams.ceiling_height_m = opts.CeilingHeight_m;
houseParams.volume_m3 = opts.FloorArea_m2 * opts.CeilingHeight_m;

% Equivalent lumped thermal conductance (UA = 1/R_th) and heat capacity (C)
% Baseline matches reference house in docs/decision-log.md & models/integrated/init_stubs.m
houseParams.UA_W_per_K = opts.UA_W_per_K;
houseParams.R_th_K_per_W = 1.0 / opts.UA_W_per_K;
houseParams.C_thermal_J_per_K = opts.C_thermal_J_per_K;
houseParams.tau_s = opts.C_thermal_J_per_K / opts.UA_W_per_K;
houseParams.tau_h = houseParams.tau_s / 3600.0;
houseParams.T_init_degC = opts.T_init_degC;

% Standalone constant-T_amb test inputs (for Issue #2 verification)
houseParams.T_amb_const_degC = opts.T_amb_const_degC;
houseParams.Q_heat_const_W = opts.Q_heat_const_W;
houseParams.Q_solar_const_W = opts.Q_solar_const_W;
houseParams.Q_int_const_W = opts.Q_int_const_W;

if opts.AssignToBase
    assignin("base", "houseParams", houseParams);
    assignin("base", "floor_area_m2", houseParams.floor_area_m2);
    assignin("base", "ceiling_height_m", houseParams.ceiling_height_m);
    assignin("base", "UA_house", houseParams.UA_W_per_K);
    assignin("base", "C_house", houseParams.C_thermal_J_per_K);
    assignin("base", "T_init_house", houseParams.T_init_degC);
    assignin("base", "T_amb_const", houseParams.T_amb_const_degC);
    assignin("base", "Q_heat_const", houseParams.Q_heat_const_W);
    assignin("base", "Q_solar_const", houseParams.Q_solar_const_W);
    assignin("base", "Q_int_const", houseParams.Q_int_const_W);
end
end
