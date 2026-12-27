# Electrification of Household Heating (Simscape)

Modeling and simulation of an **electrically heated residential house** in MATLAB / Simulink / Simscape: household thermal model, electric heating system models (e.g., storage radiator and heat pump), daily and annual efficiency analysis, and data-driven recommendations for **individuals, industry, and government**.

This project is based on the **Electrification of Household Heating** challenge in the [MATLAB and Simulink Challenge Project Hub](https://github.com/mathworks/MATLAB-Simulink-Challenge-Project-Hub/tree/main/projects/Electrification%20of%20Household%20Heating).

![System overview: house, heat loss, electric heater, and power grid](electrification%20household%20heating/docs/images/hero-concept.png)

*Conceptual illustration, not simulation output.*

**Project Manager:** Syarief Choirul Anwar · **Target Completion:** January 30, 2027

---

## What We Model

A house loses heat through walls, windows, roof, and air infiltration, and gains heat from the heating system, solar radiation, and occupant activity. Our core question: **which electric heating technology is most efficient, and how well does the building retain heat?**

### House as an Electrical Network

The house is represented as a thermal RC network: temperature = voltage, heat flow = current, thermal mass = capacitance.

![Thermal RC network of the house model](electrification%20household%20heating/docs/images/house-rc-network.png)

### Three Heating Technologies

![Comparison of resistive heater, storage radiator, and heat pump](electrification%20household%20heating/docs/images/heater-technologies.png)

### Model Architecture

![Model architecture and ownership per role](electrification%20household%20heating/docs/images/architecture.png)

*All figures in this section are conceptual illustrations. SVG sources are available in [docs/images/src/](electrification%20household%20heating/docs/images/src/).*

## Team and Roles

| Role | Name | Focus | Deliverable |
|---|---|---|---|
| 1. House Thermal Modeler | Muhammad Raiz Belyaa ([@R41ZzZ](https://github.com/R41ZzZ)) | Building physics in Simscape: conduction, convection, radiation, thermal inertia | Stable house model (`models/house_thermal/`) |
| 2. Heating System Modeler | Michael Aditya Patria Wijanarko ([@MadutttYa](https://github.com/MadutttYa)) | Electric heating technology, COP, power consumption | Heater block + COP calculation (`models/heating_system/`) |
| 3. Integrator, Analyst, **PM** | Syarief Choirul Anwar ([@SYARIEFANWAR](https://github.com/SYARIEFANWAR)) | Integration, validation, data analysis, recommendations, schedule | Integrated model, efficiency plots, recommendations (`models/integrated/`, `analysis/`, `docs/`) |

File ownership: **one `.slx` file = one owner.** Full rules are in [00-team-charter.md](electrification%20household%20heating/docs/00-team-charter.md).

## Roadmap (Dec 23, 2026 – Jan 30, 2027)

| Milestone | Due Date | Key Deliverables |
|---|:---:|---|
| **M1** Setup & Model Foundations | Dec 28, 2026 | Simscape verified for all members, house v0.1, heater v0.1, **interface contract v1.0 frozen** |
| **M2** Detailed Models & Walking Skeleton | Jan 10, 2027 | Detailed house + electric heater (heat pump / storage radiator) running with stubs & KPIs |
| **M3** Integration, Scenarios & Validation | Jan 20, 2027 | Integrated model, daily & annual simulations running, trend validation V1–V7 complete |
| **M4** Analysis, Recommendations & Release | Jan 30, 2027 | Efficiency plots, recommendations (Individual/Industry/Government), final report, release `v1.0` |

### Status

- [ ] M1 Setup & Model Foundations (Dec 28, 2026)
- [ ] M2 Detailed Models & Walking Skeleton (Jan 10, 2027)
- [ ] M3 Integration, Scenarios & Validation (Jan 20, 2027)
- [ ] M4 Analysis, Recommendations & Release (Jan 30, 2027)

## Team Workflow

- **Task tracking is centralized in [GitHub Issues](https://github.com/SYARIEFANWAR/electrification-household-heating/issues).**
- **Async-first communication.** Daily 1-message update (before 20:00 WIB), 24-hour response SLA, blockers reported the same day.
- **Weekly 30-minute sync** (Monday 19:00 WIB) to lock interfaces, not to do implementation work.
- **Cross-review** at every milestone, performed by someone other than the author.
- **Interfaces are contracts.** Signals, units, heat-flow sign conventions, and solver settings are defined in [02-interface-contract.md](electrification%20household%20heating/docs/02-interface-contract.md). Changes require an *Interface change* issue.
- **Modular design.** Each model runs standalone with stubs so no one is blocked waiting for another model to finish.
- **Trend and relative validation**, not absolute matching against real metered house data ([03-validation-plan.md](electrification%20household%20heating/docs/03-validation-plan.md)).

### Git Workflow

```text
main                 always runnable, updated only via Pull Request
 ├─ house/<feature>   Role 1 (@R41ZzZ)
 ├─ heater/<feature>  Role 2 (@MadutttYa)
 └─ integ/<feature>   Role 3 (@SYARIEFANWAR)
```

Pull Requests require 1 reviewer who is not the author (template in `.github/`). Because `.slx` files are binary, never edit another owner's `.slx` file.

## Repository Structure

```text
.
├── README.md
└── electrification household heating/
    ├── .github/                 # issue & PR templates, CODEOWNERS
    ├── docs/
    │   ├── 00-team-charter.md   # 1-page team charter
    │   ├── 01-project-plan.md   # milestones, gates, Gantt
    │   ├── 02-interface-contract.md
    │   ├── 03-validation-plan.md
    │   ├── 04-risk-register.md
    │   ├── 05-recommendations-outline.md
    │   ├── 06-official-task-mapping.md
    │   ├── decision-log.md
    │   ├── images/              # README figures (PNG) + SVG sources in src/
    │   └── templates/           # daily update, weekly sync, milestone review, cross-review
    ├── models/
    │   ├── house_thermal/       # Role 1 (@R41ZzZ)
    │   ├── heating_system/      # Role 2 (@MadutttYa)
    │   ├── integrated/          # Role 3 (@SYARIEFANWAR)
    │   └── shared/              # shared libraries and parameters
    ├── analysis/                # compute_kpis.m, scenario & plotting scripts
    ├── data/                    # weather, tariffs, datasheet extracts (with sources)
    ├── results/                 # simulation outputs, validation, figures
    ├── reports/                 # final report and presentation
    └── scripts/                 # setup_github.sh, seed_issues.tsv
```

## Reported KPIs

| KPI | Definition |
|---|---|
| Electrical energy | `∫ P_elec dt` in kWh |
| Period COP | Heat delivered / electrical energy |
| Peak load | `max(P_elec)` in kW |
| Discomfort | Degree-hours below (setpoint − band) |
| Comfort time | Percentage of time with `|T_in − T_set| ≤ band` |

Calculation function: [compute_kpis.m](electrification%20household%20heating/analysis/compute_kpis.m).

## Results

> To be populated in M4 before January 30, 2027. The images below are **placeholders**: replace them with actual screenshots/plots (PNG, same filenames) in `docs/images/`.

| House model (Simscape) | Heater model (Simscape) |
|---|---|
| ![House model](electrification%20household%20heating/docs/images/simscape-house-model.png) | ![Heater model](electrification%20household%20heating/docs/images/simscape-heater-model.png) |

| Indoor temperature vs setpoint | Energy and COP by technology |
|---|---|
| ![Temperature results](electrification%20household%20heating/docs/images/sim-result-temperature.png) | ![Efficiency results](electrification%20household%20heating/docs/images/sim-result-efficiency.png) |

## License and Data

Decide the repository license with the team. Record the source and license of every dataset in `electrification household heating/data/README.md`.

## Team

**Project Manager and Integrator:** Syarief Choirul Anwar ([@SYARIEFANWAR](https://github.com/SYARIEFANWAR))  
**House Thermal Modeler:** Muhammad Raiz Belyaa ([@R41ZzZ](https://github.com/R41ZzZ))  
**Heating System Modeler:** Michael Aditya Patria Wijanarko ([@MadutttYa](https://github.com/MadutttYa))
