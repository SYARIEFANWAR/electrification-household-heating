function kpis = compute_kpis(t, T_in, T_set, P_elec, Q_heat, opts)
%COMPUTE_KPIS  Key performance indicators from logged simulation signals.
%
%   kpis = compute_kpis(t, T_in, T_set, P_elec, Q_heat)
%   kpis = compute_kpis(..., band=1.0)
%
%   Inputs (names and units follow docs/02-interface-contract.md)
%     t       [s]   time vector
%     T_in    [degC] indoor air temperature
%     T_set   [degC] setpoint temperature
%     P_elec  [W]   electrical power drawn by the heating system (>= 0)
%     Q_heat  [W]   heat delivered to the room (>= 0)
%     band    [K]   comfort band around the setpoint (default 1.0)
%
%   Output: struct with
%     E_elec_kWh      electrical energy consumed
%     E_heat_kWh      heat delivered
%     COP_period      E_heat / E_elec over the period (NaN if no consumption)
%     P_peak_kW       peak electrical power
%     discomfort_Kh   degree-hours below (T_set - band)
%     comfort_pct     percentage of time with |T_in - T_set| <= band
%
%   For daily values call it on the slice of each day, e.g. idx = t >= d*86400 & t < (d+1)*86400.
%   NOTE: template written for this project, check it against a hand calculation (see V1 in docs/03).

arguments
    t      (:,1) double
    T_in   (:,1) double
    T_set  (:,1) double
    P_elec (:,1) double
    Q_heat (:,1) double
    opts.band (1,1) double = 1.0
end

assert(numel(t) > 1 && all(diff(t) > 0), 'compute_kpis:time', 't must be strictly increasing');
n = numel(t);
assert(all([numel(T_in) numel(T_set) numel(P_elec) numel(Q_heat)] == n), ...
       'compute_kpis:size', 'All signals must have the same length as t');

J_per_kWh = 3.6e6;
kpis.E_elec_kWh = trapz(t, P_elec) / J_per_kWh;
kpis.E_heat_kWh = trapz(t, Q_heat) / J_per_kWh;

if kpis.E_elec_kWh > 0
    kpis.COP_period = kpis.E_heat_kWh / kpis.E_elec_kWh;
else
    kpis.COP_period = NaN;
end

kpis.P_peak_kW = max(P_elec) / 1e3;

shortfall = max((T_set - opts.band) - T_in, 0);          % K below the comfort band
kpis.discomfort_Kh = trapz(t, shortfall) / 3600;          % K*h

inBand = double(abs(T_in - T_set) <= opts.band);
kpis.comfort_pct = 100 * trapz(t, inBand) / (t(end) - t(1));
end
