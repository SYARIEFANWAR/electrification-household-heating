# Risk Register

Scale: Likelihood (L) and Impact (I) = Low / Medium / High. Reviewed at every weekly sync.

| # | Risk | L | I | Mitigation | Contingency | Owner |
|---|---|---|---|---|---|---|
| R1 | Integration fails due to unit, sign, or solver mismatch | H | H | Freeze interface contract in M1, walking skeleton in M2, `check_interface.m` | Interface-change issue, 1-hour 3-way debug session | PM |
| R2 | House or heater model delayed | M | H | Modular design: each model runs standalone with stubs; start with v0.1 | Cut *Could* scope, use simpler model for integration | PM |
| R3 | Unstable solver or slow annual simulation | M | M | Set `MaxStep`, test single day first, consider seasonal runs | Simplify model or use representative weekly profiles | PM + Role 1 |
| R4 | `.slx` binary merge conflicts | M | M | One file = one owner, branch workflow, PR reviews | Keep one version, re-apply other changes from notes | All |
| R5 | MATLAB license or Simscape toolbox missing for a member | M | H | Check `ver` in week 1, prepare MATLAB Online or campus license | Reassign toolbox-dependent tasks to members with access | PM |
| R6 | Validation takes unbounded time | M | M | Trend and relative validation only (see `03-validation-plan.md`) | Stop once agreed pass criteria are met | PM |
| R7 | Member unresponsive or busy with exams | M | H | 24h response SLA, daily updates, exam dates logged in week 1 | Redistribute *Should/Could* tasks, escalate to advisor | PM |
| R8 | PM + Integrator workload too heavy | M | M | Integrator does not build physics from scratch; split analysis in M4 | Delegate building/heater write-ups to Role 1 & Role 2 | PM |
| R9 | Weather data unavailable or hard to parse | M | M | Decide source in M1, prepare synthetic sinusoidal fallback | Use synthetic sinusoidal profile and document assumptions | PM |
