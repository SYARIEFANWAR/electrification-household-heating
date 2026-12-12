# analysis/

Owner: Integrator / Analyst (PM).

| File | Status | Purpose |
|---|---|---|
| `compute_kpis.m` | ready (template) | Energy, COP, peak power, discomfort from logged signals |
| `check_interface.m` | planned, M1 | Verifies that a model logs every signal required by `docs/02-interface-contract.md` with the right units |
| `run_scenarios.m` | planned, M3 | Runs the scenario matrix (weather x insulation x heater) and saves summaries to `results/` |
| `make_figures.m` | planned, M5 | Produces the report figures into `results/figures/` |

Rule: everything in the report must be reproducible from these scripts.
