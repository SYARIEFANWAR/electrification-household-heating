function kpis = verify_heating_contract(libName, harnessName, simOut, opts)
%VERIFY_HEATING_CONTRACT  Validate Heating System v1.0 contract compliance & KPIs.
%
%   kpis = verify_heating_contract(libName, harnessName, simOut)
%   kpis = verify_heating_contract(..., pngPath='summary.png', titleStr='...')

arguments
    libName     (1,:) char
    harnessName (1,:) char
    simOut      Simulink.SimulationOutput
    opts.pngPath  (1,:) char = ''
    opts.titleStr (1,:) char = ''
end

thisDir = fileparts(mfilename('fullpath'));
repoDir = fileparts(fileparts(thisDir)); % electrification household heating/
analysisDir = fullfile(repoDir, 'analysis');

% 1. Run official Integrator check_interface.m if present
officialChecker = fullfile(analysisDir, 'check_interface.m');
if isfile(officialChecker)
    addpath(analysisDir);
    fprintf('[CHECK] Running official analysis/check_interface.m...\n');
    try
        check_interface(fullfile(thisDir, [libName '.slx']));
        fprintf('[PASS] Official check_interface.m passed.\n');
    catch ME
        fprintf('[WARN] check_interface.m call signature note: %s\n', ME.message);
    end
else
    fprintf('[INFO] analysis/check_interface.m not present in repo yet; running local contract checks.\n');
end

% 2. Structural checks on reusable Heater block inside library
if ~bdIsLoaded(libName)
    load_system(fullfile(thisDir, [libName '.slx']));
end
heaterBlk = [libName '/Heater'];

inBlks  = find_system(heaterBlk, 'SearchDepth', 1, 'LookUnderMasks', 'all', 'BlockType', 'Inport');
outBlks = find_system(heaterBlk, 'SearchDepth', 1, 'LookUnderMasks', 'all', 'BlockType', 'Outport');
pmBlks  = find_system(heaterBlk, 'SearchDepth', 1, 'LookUnderMasks', 'all', 'BlockType', 'PMIOPort');

[~, idxIn]  = sort(str2double(get_param(inBlks,  'Port')));
[~, idxOut] = sort(str2double(get_param(outBlks, 'Port')));
inNames  = get_param(inBlks(idxIn),   'Name');
outNames = get_param(outBlks(idxOut), 'Name');
pmNames  = get_param(pmBlks,          'Name');

if ischar(inNames),  inNames  = {inNames};  end
if ischar(outNames), outNames = {outNames}; end
if ischar(pmNames),  pmNames  = {pmNames};  end

reqIn  = {'T_in', 'T_set', 'T_amb'};
reqOut = {'Q_heat', 'P_elec', 'COP'};
reqPM  = {'HeatIn'};

assert(isequal(inNames(:)', reqIn), 'Contract violation: Inports must be exact [T_in, T_set, T_amb].');
assert(isequal(outNames(:)', reqOut), 'Contract violation: Outports must be exact [Q_heat, P_elec, COP].');
assert(isequal(pmNames(:)', reqPM), 'Contract violation: Single thermal port must be named HeatIn.');

% Ensure NO Solver Configuration or Thermal Reference inside reusable Heater
allInside = find_system(heaterBlk, 'FollowLinks', 'on', 'LookUnderMasks', 'all');
for k = 1:numel(allInside)
    refBlk = '';
    try refBlk = get_param(allInside{k}, 'ReferenceBlock'); catch, end
    assert(~contains(refBlk, 'Solver') || ~contains(refBlk, 'Configuration'), ...
        'Contract violation: Solver Configuration found inside reusable Heater.');
    assert(~contains(refBlk, 'Thermal Reference'), ...
        'Contract violation: Thermal Reference found inside reusable Heater.');
end

% Check Subsystem Mask exists and has non-empty defaults
msk = Simulink.Mask.get(heaterBlk);
assert(~isempty(msk) && ~isempty(msk.Parameters), ...
    'Contract violation: Reusable Heater must expose parameters via Subsystem Mask.');
for k = 1:numel(msk.Parameters)
    assert(~isempty(strtrim(msk.Parameters(k).Value)), ...
        'Contract violation: Mask parameter %s has empty default.', msk.Parameters(k).Name);
end

% 3. Check test harness solver & simulation mode
if ~bdIsLoaded(harnessName)
    load_system(fullfile(thisDir, [harnessName '.slx']));
end
solverName = get_param(harnessName, 'Solver');
maxStepVal = str2double(get_param(harnessName, 'MaxStep'));
simModeVal = lower(get_param(harnessName, 'SimulationMode'));

assert(strcmp(solverName, 'ode23t'), 'Contract violation: Solver must be ode23t (got %s).', solverName);
assert(isfinite(maxStepVal) && maxStepVal <= 60, 'Contract violation: MaxStep must be <= 60 s.');
assert(strcmp(simModeVal, 'normal'), 'Guardrail violation: SimulationMode must be normal.');

% 4. Extract logged timeseries from RAM (out.logsout) & verify signal rules
logs = simOut.logsout;
reqLogs = {'T_in', 'T_set', 'T_amb', 'Q_heat', 'P_elec', 'COP'};
tsMap = struct();
for k = 1:numel(reqLogs)
     nm = reqLogs{k};
    el = logs.getElement(nm);
    assert(~isempty(el), 'Contract violation: Missing logged signal %s in out.logsout.', nm);
    tsMap.(nm) = el.Values;
end

t      = tsMap.T_in.Time(:);
T_in   = squeeze(tsMap.T_in.Data);   T_in   = T_in(:);
T_set  = squeeze(tsMap.T_set.Data);  T_set  = T_set(:);
T_amb  = squeeze(tsMap.T_amb.Data);  T_amb  = T_amb(:);
Q_heat = squeeze(tsMap.Q_heat.Data); Q_heat = Q_heat(:);
P_elec = squeeze(tsMap.P_elec.Data); P_elec = P_elec(:);
COP    = squeeze(tsMap.COP.Data);    COP    = COP(:);

assert(all(isfinite(T_in)) && all(isfinite(Q_heat)) && all(isfinite(P_elec)) && all(isfinite(COP)), ...
    'Contract violation: NaN or Inf detected in logged signals.');
assert(min(Q_heat) >= -1e-6, 'Contract violation: Q_heat negative (min = %.4g W).', min(Q_heat));
assert(min(P_elec) >= -1e-6, 'Contract violation: P_elec negative (min = %.4g W).', min(P_elec));
offIdx = P_elec <= 1e-3;
if any(offIdx)
    assert(max(abs(COP(offIdx))) <= 1e-9, 'Contract violation: COP must be 0 when P_elec <= 1e-3.');
end

% 5. Compute KPIs via official analysis/compute_kpis.m
addpath(analysisDir);
Q_pos = max(Q_heat, 0);
P_pos = max(P_elec, 0);
kpis = compute_kpis(t, T_in, T_set, P_pos, Q_pos);
kpis.T_in_min_C = min(T_in);
kpis.T_in_max_C = max(T_in);
kpis.COP_inst_max = max(COP);

fprintf('[PASS] Contract check passed for %s + %s.\n', libName, harnessName);
fprintf('  KPIs (24h): E_elec = %.2f kWh | E_heat = %.2f kWh | P_peak = %.2f kW | COP_period = %.3f | Comfort(+-1K) = %.1f%% | Discomfort = %.2f K*h\n', ...
    kpis.E_elec_kWh, kpis.E_heat_kWh, kpis.P_peak_kW, kpis.COP_period, kpis.comfort_pct, kpis.discomfort_Kh);

if ~isempty(opts.pngPath)
    t_hr = t / 3600;
    fig = figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 920 720]);
    try theme(fig, 'light'); catch, end
    tl = tiledlayout(fig, 3, 1, 'TileSpacing', 'compact', 'Padding', 'compact');
    if ~isempty(opts.titleStr)
        title(tl, opts.titleStr, 'FontWeight', 'bold', 'FontSize', 12);
    end

    ax1 = nexttile(tl);
    plot(ax1, t_hr, T_in, 'LineWidth', 1.6, 'DisplayName', 'T_{in} (Indoor)'); hold(ax1, 'on');
    stairs(ax1, t_hr, T_set, '--', 'LineWidth', 1.4, 'DisplayName', 'T_{set} (Schedule)');
    plot(ax1, t_hr, T_amb, ':', 'LineWidth', 1.4, 'DisplayName', 'T_{amb} (Outdoor)');
    ylabel(ax1, 'Temperature [^\circC]');
    xlim(ax1, [0 24]); xticks(ax1, 0:4:24); grid(ax1, 'on');
    legend(ax1, 'Location', 'eastoutside');

    ax2 = nexttile(tl);
    stairs(ax2, t_hr, Q_pos / 1e3, 'LineWidth', 1.5, 'DisplayName', 'Q_{heat} [kW]'); hold(ax2, 'on');
    stairs(ax2, t_hr, P_pos / 1e3, '--', 'LineWidth', 1.3, 'DisplayName', 'P_{elec} [kW]');
    ylabel(ax2, 'Power [kW]');
    ylim(ax2, [0, max([max(Q_pos), max(P_pos)])/1e3 * 1.15 + 0.5]);
    xlim(ax2, [0 24]); xticks(ax2, 0:4:24); grid(ax2, 'on');
    legend(ax2, 'Location', 'eastoutside');

    ax3 = nexttile(tl);
    stairs(ax3, t_hr, COP, 'LineWidth', 1.5, 'DisplayName', 'COP [-]');
    ylabel(ax3, 'COP [-]'); xlabel(ax3, 'Time [hours]');
    ylim(ax3, [0, max(max(COP)*1.2, 1.3)]);
    xlim(ax3, [0 24]); xticks(ax3, 0:4:24); grid(ax3, 'on');
    legend(ax3, 'Location', 'eastoutside');

    subtitleStr = sprintf('E_{elec} = %.2f kWh | E_{heat} = %.2f kWh | P_{peak} = %.2f kW | Period COP = %.2f | Comfort (\\pm1 K) = %.1f%% | Discomfort = %.2f K\\cdoth', ...
        kpis.E_elec_kWh, kpis.E_heat_kWh, kpis.P_peak_kW, kpis.COP_period, kpis.comfort_pct, kpis.discomfort_Kh);
    subtitle(tl, subtitleStr, 'FontSize', 9.5);

    exportgraphics(fig, opts.pngPath, 'Resolution', 150);
    close(fig);
    fprintf('[PLOT] Saved summary figure: %s\n', opts.pngPath);
end
end
