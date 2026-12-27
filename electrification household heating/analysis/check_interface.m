function [ok, report] = check_interface(simData, opts)
%check_interface - Validate logged signals against interface contract
%   [OK, REPORT] = check_interface(SIMDATA) checks that SIMDATA contains
%   all required signals for an integrated model run, with finite values,
%   valid time vectors, temperature values in degrees Celsius, and
%   non-negative power/heat-loss conventions per
%   docs/02-interface-contract.md.
%
%   [OK, REPORT] = check_interface(SIMDATA, Mode=MODE, ThrowOnError=TF)
%   validates against MODE ("integrated", "house", or "heater"). Set
%   ThrowOnError=true to throw an error when any check fails.
%
%   See also compute_kpis, init_stubs.

arguments
    simData
    opts.Mode (1,1) string {mustBeMember(opts.Mode, ...
        ["integrated", "house", "heater"])} = "integrated"
    opts.ThrowOnError (1,1) logical = false
    opts.SignTol (1,1) double = 1e-6
end

sigMap = extractSignals(simData);

switch opts.Mode
    case "house"
        req = ["T_amb", "T_in", "Q_loss"];
    case "heater"
        req = ["T_in", "T_set", "T_amb", "Q_heat", "P_elec", "COP"];
    case "integrated"
        req = ["T_amb", "T_in", "T_set", "Q_heat", "P_elec", "COP", "Q_loss"];
end

issues = strings(0, 1);
available = string(keys(sigMap));

% 1. Check required signal presence
for i = 1:numel(req)
    s = req(i);
    if ~isKey(sigMap, s)
        issues(end+1, 1) = sprintf("Missing required signal '%s'.", s); %#ok<AGROW>
    end
end

% 2. Validate time vector, finiteness, units, and sign conventions
presentReq = intersect(req, available);
tempSignals = intersect(["T_amb", "T_in", "T_set", "T_mass"], available);
nonNegSignals = intersect(["Q_heat", "P_elec", "Q_loss"], available);

for i = 1:numel(presentReq)
    s = presentReq(i);
    ts = sigMap(s);
    t = ts.Time(:);
    y = squeeze(ts.Data);
    y = y(:);

    if isempty(t) || (numel(t) >= 2 && any(diff(t) <= 0))
        issues(end+1, 1) = sprintf( ...
            "Signal '%s' time vector must be non-empty and strictly increasing.", s); %#ok<AGROW>
    end
    if ~isempty(t) && abs(t(1)) > 1e-9
        issues(end+1, 1) = sprintf( ...
            "Signal '%s' time must start at 0 s (got %.3g s).", s, t(1)); %#ok<AGROW>
    end
    if ~all(isfinite(y(~isnan(y))))
        issues(end+1, 1) = sprintf("Signal '%s' contains Inf values.", s); %#ok<AGROW>
    end
    if s ~= "COP" && any(isnan(y))
        issues(end+1, 1) = sprintf("Signal '%s' contains NaN values.", s); %#ok<AGROW>
    end
end

% 3. Catch accidental Kelvin temperatures at degC interfaces
for i = 1:numel(tempSignals)
    s = tempSignals(i);
    ts = sigMap(s);
    y = squeeze(ts.Data);
    if median(y(:), "omitnan") > 100
        issues(end+1, 1) = sprintf( ...
            "Signal '%s' median is %.1f (>100); interface requires degC, not K.", ...
            s, median(y(:), "omitnan")); %#ok<AGROW>
    end
end

% 4. Check non-negative power and heat loss convention
for i = 1:numel(nonNegSignals)
    s = nonNegSignals(i);
    ts = sigMap(s);
    y = squeeze(ts.Data);
    minVal = min(y(:));
    if minVal < -opts.SignTol
        issues(end+1, 1) = sprintf( ...
            "Signal '%s' violates >= 0 sign convention (min = %.4g W).", ...
            s, minVal); %#ok<AGROW>
    end
end

ok = isempty(issues);
report.ok = ok;
report.mode = opts.Mode;
report.available_signals = available(:)';
report.required_signals = req;
report.issues = issues;

if ~ok && opts.ThrowOnError
    error("check_interface:ContractViolation", ...
        "Interface contract check (%s) failed:\n  - %s", ...
        opts.Mode, strjoin(issues, "\n  - "));
end
end

function sigMap = extractSignals(simData)
sigMap = configureDictionary("string", "timeseries");

if isa(simData, "Simulink.SimulationOutput")
    if isprop(simData, "logsout") && ~isempty(simData.logsout)
        ds = simData.logsout;
        sigMap = readDataset(ds, sigMap);
        return;
    end
end

if isa(simData, "Simulink.SimulationData.Dataset")
    sigMap = readDataset(simData, sigMap);
    return;
end

if isstruct(simData)
    fn = string(fieldnames(simData));
    for k = 1:numel(fn)
        val = simData.(fn(k));
        if isa(val, "timeseries")
            sigMap(fn(k)) = val;
        elseif isstruct(val) && isfield(val, "Time") && isfield(val, "Data")
            sigMap(fn(k)) = timeseries(val.Data, val.Time, "Name", fn(k));
        end
    end
    return;
end

error("check_interface:UnsupportedInput", ...
    "Expected SimulationOutput (with logsout), Dataset, or struct of timeseries.");
end

function sigMap = readDataset(ds, sigMap)
for k = 1:ds.numElements
    el = ds.get(k);
    name = string(el.Name);
    if strlength(name) > 0 && isa(el.Values, "timeseries")
        sigMap(name) = el.Values;
    end
end
end
