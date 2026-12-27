# Interface Contract (Model-to-Model Interfaces)

**Version:** v0.1 (agreed at kickoff as baseline), frozen as **v1.0 at the end of Milestone 1**.
**Document owner:** Integrator. **Changes:** only via an *Interface change* issue approved by all three members.

The values below are the team's baseline agreement. They may be refined in M1 via an *Interface change* issue before freezing.

## 1. General Conventions

| Item | Rule |
|---|---|
| Units | SI. Interface temperatures in **°C**, power in **W**, reported energy in **kWh** |
| Simulation time | seconds, starting at 0 for 00:00 on day 1 |
| Heat-flow sign | **Positive = heat entering the room** (heater warming the space). Heat loss is named `Q_loss` and reported positive |
| Electrical power sign | `P_elec` ≥ 0 (consumption) |
| Solver | Simscape: variable-step (e.g. `ode23t`), `MaxStep` ≤ 60 s. One solver chosen for the integrated model, decided by Integrator |
| Logging format | `timeseries` with exact signal names from the tables below, logged via Simulation Data Inspector or `out.logsout` |

## 2. Physical Connection (Simscape)

| Connection | From | To | Notes |
|---|---|---|---|
| `HeatIn` (Thermal conserving port) | Heating system | Room air node in house model | Single thermal port for heat delivered from heater to house |

## 3. Signals

### House Model (Role 1 — `@R41ZzZ`)

| Name | Direction | Unit | Description |
|---|---|---|---|
| `T_amb` | in | °C | Outdoor ambient temperature from weather profile (provided by Integrator) |
| `Q_solar` | in | W | Solar heat gain (0 if not yet modeled) |
| `Q_int` | in | W | Internal heat gain: occupants, appliances (0 if not yet modeled) |
| `T_in` | **out** | °C | Indoor air temperature |
| `T_mass` | out | °C | Thermal mass temperature (optional) |
| `Q_loss` | out | W | Total heat loss to outdoors |

### Heating System (Role 2 — `@MadutttYa`)

| Name | Direction | Unit | Description |
|---|---|---|---|
| `T_in` | in | °C | From house model |
| `T_set` | in | °C | Setpoint temperature (schedule from Integrator) |
| `T_amb` | in | °C | Needed for heat pump COP |
| `Q_heat` | **out** | W | Heat delivered to the room (≥ 0) |
| `P_elec` | **out** | W | Electrical power drawn (≥ 0) |
| `COP` | out | - | `Q_heat / P_elec`; for resistive heater = 1 |

### Provided by Integrator (`@SYARIEFANWAR`)

| Name | Unit | Description |
|---|---|---|
| `T_amb` profile | °C | Typical winter day and annual profile (see `data/README.md`) |
| `T_set` schedule | °C | Example: 21 °C daytime, 17 °C nighttime |
| Logger | - | Logs all signals listed above |

## 4. Required Exposed Parameters (Masked Parameters)

| Model | Parameters | Units |
|---|---|---|
| House | floor area, height, element U-values, thermal capacitance `C`, infiltration rate | m², m, W/m²K, J/K, ACH |
| Heater | nominal power, COP curve vs `T_amb`, thermostat hysteresis | W, -, K |

## 5. Compliance Check
Before opening a PR to `main`, run `analysis/check_interface.m` *(added by Integrator in M1)* to verify all required signals, units, and sign conventions match this contract.

## 6. Version History

| Version | Date | Change | Approved by |
|---|---|---|---|
| v0.1 | Dec 14, 2026 | Initial baseline agreed at kickoff | Raiz, Michael, Syarief |
