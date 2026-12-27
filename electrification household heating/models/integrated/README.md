# models/integrated/

**Owner:** Integrator / Analyst (PM) (`@SYARIEFANWAR`).

Contains the M1–M2 stubs (weather source, thermostat schedule, dummy house/heater placeholders, and signal logger) and the fully integrated model from M3.
The Integrator does not edit `models/house_thermal/` or `models/heating_system/`. If a subsystem needs changes, open a GitHub Issue.

## M1 Stub Deliverables
- `init_stubs.m` — Loads `"daily"` (24h) or `"annual"` (8760h) weather profiles (`T_amb_ts`, `Q_solar_ts`, `Q_int_ts`) and setpoint schedule (`T_set_ts`: 21 °C from 06:00–22:00, 17 °C overnight) into the MATLAB base workspace.
- `integrator_stubs_v0_1.slx` — Simulink stub test harness configured with `ode23t`, `MaxStep = 60`, and `logsout` signal logging matching `docs/02-interface-contract.md`.
- `build_stubs_model.m` — Programmatically rebuilds `integrator_stubs_v0_1.slx` and runs a 24-hour verification check with `check_interface.m` and `compute_kpis.m`.

## How Teammates Use These Stubs for Standalone Testing
1. Run `addpath('models/integrated', 'analysis'); init_stubs('daily');` in a fresh MATLAB session.
2. Copy the `From Workspace` blocks (`T_amb_ts`, `Q_solar_ts`, `Q_int_ts`, `T_set_ts`) or dummy load blocks from `integrator_stubs_v0_1.slx` into your standalone test harness.
3. After simulating (`out = sim('your_test_model');`), verify contract compliance before opening a PR:
   - House modeler (`@R41ZzZ`): `check_interface(out, Mode="house", ThrowOnError=true)`
   - Heater modeler (`@MadutttYa`): `check_interface(out, Mode="heater", ThrowOnError=true)`
