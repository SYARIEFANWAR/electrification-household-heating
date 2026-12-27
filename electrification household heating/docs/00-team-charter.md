# Team Charter (1 Page)

> Agreed at team kickoff on December 14, 2026, and adjusted for a **January 30, 2027** target completion. Changes are discussed in weekly syncs and recorded in `decision-log.md`.
> This document is the team's working agreement, not a formality.

## 1. Shared Goal
Build a Simscape model of an electrically heated residential house, compare electric heating technologies, and produce data-driven recommendations for **individuals, industry, and government** before **January 30, 2027**.

## 2. Roles and Ownership

| Role | Name | GitHub | Owns | Must NOT edit without permission |
|---|---|---|---|---|
| 1. House Thermal Modeler | Muhammad Raiz Belyaa | [@R41ZzZ](https://github.com/R41ZzZ) | `models/house_thermal/` | other folders |
| 2. Heating System Modeler | Michael Aditya Patria Wijanarko | [@MadutttYa](https://github.com/MadutttYa) | `models/heating_system/` | other folders |
| 3. Integrator, Analyst, **Project Manager** | Syarief Choirul Anwar | [@SYARIEFANWAR](https://github.com/SYARIEFANWAR) | `models/integrated/`, `analysis/`, `docs/`, `scripts/` | models owned by Role 1 and 2 |

**Golden rule:** one Simulink model file (`.slx`) = one owner. Because `.slx` is binary and cannot be auto-merged, two people must never edit the same `.slx` file.

The Integrator **does not build physics from scratch**. They build stubs (simple placeholder blocks), test integration, run scenarios, and analyze results. If Role 1 or 2 is overloaded, the PM helps via clear issues rather than editing their models directly.

## 3. Tools

| Need | Tool |
|---|---|
| Models and code | GitHub (this repo), MATLAB + Simulink + Simscape |
| Tasks and milestones | GitHub Issues (single source of truth) |
| Quick chat | WhatsApp team group; key decisions logged in GitHub Issues / `decision-log.md` |
| Docs & report drafts | Notion & Google Docs |
| Online meetings | Google Meet |

## 4. Communication Rhythm (Async-First)

| Rhythm | When | Content |
|---|---|---|
| Daily update | Every workday before 20:00 WIB, 1 message in team channel | Done X, Next Y, Blocker Z (`docs/templates/daily-update.md`) |
| Weekly sync | Every **Monday 19:00 WIB**, **30 min**, online | Lock interfaces, not do implementation (`docs/templates/weekly-sync.md`) |
| Cross-review | At each milestone, max 48 hours | Reviewed by a teammate, not the author (`docs/templates/cross-review-checklist.md`) |
| Milestone gate | End of each milestone | PM leads go / no-go review (`docs/templates/milestone-review.md`) |

## 5. Working Rules
1. **24-hour response SLA.** If you cannot reply within 24 hours, notify the team in advance.
2. **Report blockers the same day** using the *Blocker* issue template; do not wait for the weekly sync.
3. **Interface changes** (signals, units, heat-flow sign, sample time) require an *Interface change* issue approved by all three members. See `docs/02-interface-contract.md`.
4. **`main` is always runnable.** Work on branches: `house/<feature>`, `heater/<feature>`, `integ/<feature>`. Merge via Pull Request with 1 non-author reviewer.
5. **SI units** at all interfaces: temperature in °C, power in W, reported energy in kWh.
6. **Log key decisions** in `docs/decision-log.md` (what, why, who, when).
7. **Technical disagreements:** time-box a quick test of both options (max 1 day) and choose based on results. If still deadlocked, the PM decides and logs it.
8. **Always reproducible:** results included in the report must be reproducible from the repo with a single script.

## 6. Definition of Done (applies to all tasks)
- [ ] Runs from a fresh MATLAB session with no missing variables
- [ ] Results (plots or numbers) attached to the issue or PR
- [ ] Cross-reviewed by a teammate
- [ ] Complies with the interface contract

## 7. Schedule Slippage (Scope-Cutting Rule)
Priorities **Must / Should / Could** are labeled on issues. If a milestone slips by more than 2 workdays, the PM immediately cuts *Could* tasks first, then *Should*. *Must* tasks are not cut without advisor/supervisor approval.

## 8. Agreement
- [x] Muhammad Raiz Belyaa  - [x] Michael Aditya Patria Wijanarko  - [x] Syarief Choirul Anwar

Agreed at kickoff, December 14, 2026.
