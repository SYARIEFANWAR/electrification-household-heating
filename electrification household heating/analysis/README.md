# analysis/

**Owner:** Integrator / Analyst (PM) (`@SYARIEFANWAR`).

| File | Status | Purpose |
|---|---|---|
| `compute_kpis.m` | ready | Computes electrical energy (`kWh`), heat delivered, period COP, peak power (`kW`), discomfort (`K·h`), and comfort percentage |
| `check_interface.m` | ready (M1) | Verifies that a model logs every signal required by `docs/02-interface-contract.md` (`"house"`, `"heater"`, or `"integrated"` mode) with valid units (`°C`, `W`) and non-negative sign conventions |
| `generate_weather_profiles.m` | ready (M1) | Generates `data/weather_winter_day.csv` (24h) and `data/weather_annual.csv` (8760h) |
| `run_scenarios.m` | planned, M3 | Runs the scenario matrix (weather × insulation × heater) and saves summaries to `results/` |
| `make_figures.m` | planned, M4 | Produces final report figures into `results/figures/` |

Rule: everything in the report must be reproducible from these scripts.
