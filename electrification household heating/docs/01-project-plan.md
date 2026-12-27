# Project Plan and Milestones

**Planned duration:** ~5 weeks (**December 23, 2026 – January 30, 2027**).
**Strategy:** build a **"walking skeleton"** as early as possible (the simplest end-to-end chain: weather → house → heater → KPIs), then enrich the physics models incrementally so integration risks surface early.

## Milestone Summary

| # | Milestone | Target Date | Key Deliverables | Gate (Exit Criteria) |
|---|---|:---:|---|---|
| **M1** | Setup & Model Foundations | Dec 28, 2026 | Repo & access ready, house v0.1 (lumped), heater v0.1 (ideal), stubs, **interface contract v1.0 frozen** | All members run Simscape; contract agreed |
| **M2** | Detailed Models & Walking Skeleton | Jan 10, 2027 | House v1.0 (conduction, convection, radiation, inertia), heater v1.0 (heat pump / storage radiator, control), closed-loop skeleton + `compute_kpis.m` | One script runs end-to-end; each model passes standalone validation |
| **M3** | Integration, Scenarios & Validation | Jan 20, 2027 | Integrated detailed model, daily & annual scenario matrix executed, validation V1–V7 | All *Must* scenarios run without solver errors |
| **M4** | Analysis, Recommendations & Release | Jan 30, 2027 | Daily/annual efficiency plots, sensitivity analysis, building & heater write-ups, recommendations (Individual, Industry, Government), final report, release `v1.0` | Reproducibility test passes from fresh clone |

```mermaid
gantt
    title Project Schedule (Dec 23, 2026 – Jan 30, 2027)
    dateFormat  YYYY-MM-DD
    axisFormat  %d %b
    section Setup
    M1 Setup & Interface Contract :m1, 2026-12-23, 6d
    section Role 1 House
    House v0.1 & v1.0 Detailed    :h1, 2026-12-24, 17d
    Building-side Analysis        :h2, 2027-01-20, 8d
    section Role 2 Heater
    Heater v0.1 & v1.0 Detailed   :p1, 2026-12-24, 17d
    Heater Comparison Analysis    :p2, 2027-01-20, 8d
    section Role 3 Integrator / PM
    Stubs & Walking Skeleton      :i1, 2026-12-24, 17d
    Integration & Validation      :crit, i2, 2027-01-11, 10d
    KPI Plots & Recommendations   :i3, 2027-01-21, 10d
```

## Tracking
All active tasks and milestones are tracked in **GitHub Issues** (`#1`–`#13`).
