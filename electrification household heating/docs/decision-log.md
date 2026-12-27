# Decision Log

Record key decisions here — one row per decision.

| Date | Decision | Rationale | Alternatives Rejected | Decided By |
|---|---|---|---|---|
| Dec 14, 2026 | **Reference house:** single-story, ~100 m², 2.5 m ceiling height, single-zone initially. Two insulation variants: *older standard* and *well-insulated* | Simple enough to finish on time, rich enough to compare insulation impact | Multi-zone from the start (too risky for M1–M2) | Team |
| Dec 14, 2026 | **Heating technologies compared:** (1) resistive heater as baseline, (2) heat pump (primary), (3) storage radiator (secondary/stretch) | Covers fixed efficiency (COP = 1), temperature-dependent efficiency, and load-shifting | Underfloor heating and electric boiler: deferred | Team |
| Dec 14, 2026 | **Weather:** start with synthetic sinusoidal profile (typical winter day) to unblock integration; replace/augment with public typical meteorological year data | Avoids blocking the walking skeleton on data wrangling | Real weather data in M1 (risk of delay) | Syarief + Raiz |
| Dec 14, 2026 | **Setpoint:** 21 °C from 06:00–22:00, 17 °C overnight. **Comfort band:** ±1 K | Typical household schedule, easy to explain | Constant 21 °C (ignores night setback) | Team |
| Dec 14, 2026 | **Solver:** variable-step `ode23t`, `MaxStep` 60 s, single solver for integrated model | Well-suited for stiff thermal networks and fast annual runs | Fixed-step (slower or less accurate for thermal dynamics) | Syarief + Raiz |
| Dec 14, 2026 | **Validation:** trend and relative comparisons only (V1–V7), not absolute matching to real metered houses | Real metered house data is hard to obtain and risks unbounded scope | Absolute validation | Team |
| Dec 14, 2026 | **One owner per `.slx` file**, branch workflow, merge via PR with non-author reviewer | Binary `.slx` files cannot be auto-merged | Concurrent edits on the same `.slx` file | Team |
| Dec 14, 2026 | **Rhythm:** daily WhatsApp update before 20:00 WIB, Monday 19:00 WIB sync (30 min), 24h response SLA | Minimizes offline/long meetings | Long weekly meetings | Team |
| Dec 22, 2026 | **Compressed schedule:** target completion **January 30, 2027**; task tracking centralized in **GitHub Issues** (`#1`–`#13`) | Matches PKL S1 deadline and avoids split trackers | 12-week schedule (March 5, 2027) and dual Notion/GitHub task lists | Team |
