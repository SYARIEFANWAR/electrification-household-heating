# Recommendations Outline

The *Draft Recommendation* column currently holds the team's **initial hypotheses**. In M4, each hypothesis is confirmed, revised, or rejected based on **simulation results**, not opinion. Every recommendation must cite a specific plot or figure in `results/`.

| Audience | Questions Answered | Evidence from Simulation | Draft Recommendation |
|---|---|---|---|
| **Individuals / Households** | Which electric heater is most cost/energy efficient for this house type? What is the impact of insulation and setpoint? | Energy KPIs, daily COP, insulation sensitivity | **Hypothesis (unverified):** heat pumps yield the lowest electricity consumption in mild weather, with reduced advantage at very low outdoor temperatures; better insulation lowers energy demand across all technologies. |
| **Industry** (heater manufacturers, developers) | Where is efficiency lost? What product improvements matter most? | COP vs outdoor temperature, peak load behavior | **Hypothesis (unverified):** heat pump COP drops as outdoor temperature falls, so product R&D should target low-temperature performance and controls that avoid frequent on-off cycling. |
| **Government** | Which policies are most effective (insulation standards, incentives, tariffs)? | Peak consumption, scenario comparison | **Hypothesis (unverified):** building insulation standards and time-of-use (off-peak) tariffs reduce peak grid load, especially for storage radiators. |

Writing rule: one recommendation = one claim + one piece of evidence + one boundary condition ("applies to house type ... under weather profile ...").
