# Validation Plan

Validation is performed at the **trend and relative comparison level**, not absolute matching against real metered house data (which is difficult to obtain). Valid claims look like: "under weather profile X, heater A consumes less energy than heater B." Absolute claims such as "this house uses 4,213 kWh/year" are not made.

| ID | Test | Method | Pass Criterion | Owner |
|---|---|---|---|---|
| V1 | Energy conservation | Compare energy input (`∫(Q_heat + Q_solar + Q_int) dt`) against change in stored energy + `∫Q_loss dt` | Discrepancy < 1% | Integrator |
| V2 | Steady state | Apply constant `Q_heat` and constant `T_amb`, wait for steady state | `T_in ≈ T_amb + Q/UA` (hand calculation), error < 2% | Role 1 |
| V3 | Time constant | Apply a step change in `T_amb` or `Q_heat` | `τ ≈ C/UA` from hand calculation, error < 10% | Role 1 |
| V4 | Resistive heater | Run resistive heater | `P_elec = Q_heat` (COP = 1) at all times | Role 2 |
| V5 | Heat pump COP curve | Sweep `T_amb` | COP decreases as outdoor temperature drops, matching referenced datasheet/literature | Role 2 |
| V6 | Sensitivity direction | Increase insulation, lower setpoint | Energy consumption decreases, consistent with physics | Integrator |
| V7 | Reproducibility | Fresh clone of repo, run main script | Reported numbers match the report identically | All |

Results for each test are recorded in `results/validation/` (plot + 3-line summary).
