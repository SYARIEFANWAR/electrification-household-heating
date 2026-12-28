function results = test_house_v01(opts)
%test_house_v01 - Standalone constant-T_amb verification for house_v0_1.slx
%   RESULTS = test_house_v01() runs house_v0_1.slx from a clean workspace
%   for both:
%     1) 24-hour default run (T_amb = 5 degC, Q_heat = 2400 W), and
%     2) Extended 7-day run to verify analytical V2 (steady state) and
%        V3 (time constant tau = C/UA) against docs/03-validation-plan.md.
%   Also runs analysis/check_interface.m (Mode="house") when available and
%   saves the verification plot to results/validation/house_v01_const_tamb_test.png.
%
%   See also init_house_v01, build_house_v01.

arguments
    opts.SavePlot (1,1) logical = true
end

here = fileparts(mfilename("fullpath"));
rootDir = fullfile(here, "..", "..");
analysisDir = fullfile(rootDir, "analysis");
addpath(here);
if isfolder(analysisDir)
    addpath(analysisDir);
end

mdl = "house_v0_1";
if bdIsLoaded(mdl)
    close_system(mdl, 0);
end

% 1. Fresh-session default 24h simulation (InitFcn loads init_house_v01)
fprintf("=== Test 1: Fresh-session 24h constant-T_amb simulation ===\n");
out24 = sim(mdl);
hp = evalin("base", "houseParams");

t24 = out24.logsout.get("T_in").Values.Time(:);
Tin24 = squeeze(out24.logsout.get("T_in").Values.Data);
Tin24 = Tin24(:);
Qloss24 = squeeze(out24.logsout.get("Q_loss").Values.Data);
Qloss24 = Qloss24(:);
Tamb24 = squeeze(out24.logsout.get("T_amb").Values.Data);
Tamb24 = Tamb24(:);

% Analytical RC solution: T(t) = T_ss + (T_0 - T_ss) * exp(-t / tau)
T_ss_exact = hp.T_amb_const_degC + ...
    (hp.Q_heat_const_W + hp.Q_solar_const_W + hp.Q_int_const_W) / hp.UA_W_per_K;
tau_exact = hp.tau_s;
Tin24_exact = T_ss_exact + (hp.T_init_degC - T_ss_exact) * exp(-t24 / tau_exact);
maxErr24_K = max(abs(Tin24 - Tin24_exact));

fprintf("24h run: T_in(0)=%.3f degC -> T_in(24h)=%.3f degC (exact=%.3f degC, max err=%.4g K)\n", ...
    Tin24(1), Tin24(end), Tin24_exact(end), maxErr24_K);
fprintf("24h run: Q_loss(0)=%.2f W -> Q_loss(24h)=%.2f W\n", Qloss24(1), Qloss24(end));

% Run check_interface if available on path
interfaceOk = NaN;
if exist("check_interface", "file") == 2
    [interfaceOk, rep] = check_interface(out24, Mode="house", ThrowOnError=true);
    fprintf("check_interface (Mode=""house"") PASSED: %d (signals: %s)\n", ...
        interfaceOk, strjoin(rep.available_signals, ", "));
else
    fprintf("Note: analysis/check_interface.m not yet merged in this branch; skipped.\n");
end

% 2. Extended run (7 days = 604800 s > 6*tau) for V2 steady-state & V3 tau check
fprintf("\n=== Test 2: Extended 7-day run (V2 Steady State & V3 Time Constant) ===\n");
simIn = Simulink.SimulationInput(mdl);
simIn = simIn.setModelParameter("StopTime", "604800");
outSS = sim(simIn);

tSS = outSS.logsout.get("T_in").Values.Time(:);
TinSS = squeeze(outSS.logsout.get("T_in").Values.Data);
TinSS = TinSS(:);
QlossSS = squeeze(outSS.logsout.get("Q_loss").Values.Data);
QlossSS = QlossSS(:);
TinSS_exact = T_ss_exact + (hp.T_init_degC - T_ss_exact) * exp(-tSS / tau_exact);

T_ss_sim = TinSS(end);
Q_loss_sim = QlossSS(end);
v2_err_pct = 100 * abs(T_ss_sim - T_ss_exact) / abs(T_ss_exact);

% V3: time when T_in reaches T_0 + (1 - exp(-1))*(T_ss - T_0)
T_tau_target = hp.T_init_degC + (1 - exp(-1)) * (T_ss_exact - hp.T_init_degC);
tau_sim = interp1(TinSS, tSS, T_tau_target, "linear");
v3_err_pct = 100 * abs(tau_sim - tau_exact) / tau_exact;

fprintf("V2 Steady State: T_in_sim=%.4f degC vs exact=%.4f degC (err=%.4f%%, pass < 2%%)\n", ...
    T_ss_sim, T_ss_exact, v2_err_pct);
fprintf("   Steady Q_loss: %.2f W vs Q_heat=%.2f W\n", Q_loss_sim, hp.Q_heat_const_W);
fprintf("V3 Time Constant: tau_sim=%.1f s (%.2f h) vs exact=%.1f s (%.2f h) (err=%.4f%%, pass < 10%%)\n", ...
    tau_sim, tau_sim/3600, tau_exact, tau_exact/3600, v3_err_pct);

assert(v2_err_pct < 2.0, "V2 steady-state error exceeded 2%%!");
assert(v3_err_pct < 10.0, "V3 time-constant error exceeded 10%%!");
assert(min(QlossSS) >= -1e-6, "Q_loss sign convention violated!");

% 3. Save verification plot for PR #2
plotPath = fullfile(rootDir, "results", "validation", "house_v01_const_tamb_test.png");
if opts.SavePlot
    valDir = fileparts(plotPath);
    if ~isfolder(valDir)
        mkdir(valDir);
    end
    fig = figure("Visible", "off", "Position", [100, 100, 860, 560]);
    tiledlayout(2, 1, "TileSpacing", "compact", "Padding", "compact");

    nexttile;
    plot(tSS/3600, TinSS, "LineWidth", 2.0, "DisplayName", "T_{in} (Simscape)"); hold on;
    plot(tSS/3600, TinSS_exact, "--", "LineWidth", 1.4, "DisplayName", "T_{in} (Analytical RC)");
    yline(T_ss_exact, ":", "LineWidth", 1.2, "DisplayName", ...
        sprintf("Steady-state target (%.1f °C)", T_ss_exact));
    yline(hp.T_amb_const_degC, "-.", "LineWidth", 1.2, "DisplayName", ...
        sprintf("T_{amb} const (%.1f °C)", hp.T_amb_const_degC));
    xline(tau_exact/3600, ":", "Color", [0.4 0.4 0.4], "DisplayName", ...
        sprintf("\\tau = C/UA = %.1f h", tau_exact/3600));
    ylabel("Temperature (°C)");
    title(sprintf("House v0.1 Constant-T_{amb} Test (UA=%.0f W/K, C=%.1e J/K, Q_{heat}=%.0f W)", ...
        hp.UA_W_per_K, hp.C_thermal_J_per_K, hp.Q_heat_const_W));
    legend("Location", "east");
    grid on;
    ylim([0, 24]);

    nexttile;
    plot(tSS/3600, QlossSS, "LineWidth", 1.8, "DisplayName", "Q_{loss} (Simscape, positive out)"); hold on;
    yline(hp.Q_heat_const_W, "--", "LineWidth", 1.3, "DisplayName", ...
        sprintf("Q_{heat} input (%.0f W)", hp.Q_heat_const_W));
    xlabel("Time (hours)");
    ylabel("Heat Flow Rate (W)");
    title(sprintf("V2 Steady-State Error = %.3f%% | V3 \\tau Error = %.3f%% | Final Q_{loss} = %.1f W", ...
        v2_err_pct, v3_err_pct, Q_loss_sim));
    legend("Location", "southeast");
    grid on;

    print(fig, char(plotPath), "-dpng", "-r150");
    close(fig);
    fprintf("\nSaved verification plot: %s\n", plotPath);
end

close_system(mdl, 0);

results.out24 = out24;
results.outSS = outSS;
results.T_ss_sim = T_ss_sim;
results.T_ss_exact = T_ss_exact;
results.v2_err_pct = v2_err_pct;
results.tau_sim_s = tau_sim;
results.tau_exact_s = tau_exact;
results.v3_err_pct = v3_err_pct;
results.maxErr24_K = maxErr24_K;
results.interfaceOk = interfaceOk;
results.plotPath = plotPath;
end
