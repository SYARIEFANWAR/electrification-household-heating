# models/heating_system/

**Owner:** Role 2, Heating System Modeler (`@MadutttYa`). Others do not edit files here.

## Deliverables
- `heater_v0_1.slx`: ideal resistive heater (COP = 1) Simulink Library + `test_heater_v0_1.slx` standalone 24h harness (M1, built by `build_heater_v01.m`)
- `heater_heatpump_proto.slx`: Carnot-calibrated Simscape Thermal air-source heat pump prototype Library + `test_heater_heatpump_proto.slx` harness (M2 prototype, built by `build_heater_heatpump_proto.m`)
- `refrigeration_to_heatpump_notes.md`: study & benchmark comparing MathWorks `TwoPhaseFluidRefrigeration` (`2P`) against Carnot-calibrated Thermal modeling
- `verify_heating_contract.m`: automated v1.0 interface contract & `compute_kpis.m` verifier

## Must Follow
`docs/02-interface-contract.md`: inputs `T_in`, `T_set`, `T_amb`; outputs `Q_heat`, `P_elec`, `COP`; single thermal conserving port `HeatIn` (no `Solver Configuration` or `Thermal Reference` inside the reusable library block).

## Data Sources
List every datasheet / paper used for COP curves and radiator specs here, with link and date accessed.

| Parameter | Value | Source |
|---|---|---|
| `P_nom` / `Q_nom` | `6000 W` | Residential space-heating baseline sizing for single-zone winter envelope (`UA = 160 W/K`, $\Delta T_{\text{design}} \approx 25\text{ K}$) |
| `dT_hyst` | `1.0 K` ($\pm 0.5\text{ K}$) | Standard residential room-thermostat deadband within $\pm 1.0\text{ K}$ comfort band (`analysis/compute_kpis.m`) |
| `eta_carnot` | `0.45` | Staffell et al. (2012), *Energy & Environmental Science* 5(11), 9291–9306 ("A review of domestic heat pumps": real ASHP Carnot efficiency $0.40\text{–}0.50$), accessed 2026-12-27 |
| `dT_pinch_cond`, `dT_pinch_evap` | `15 K`, `5 K` | Low-temperature hydronic/fan-coil condenser approach ($T_{\text{cond}} \approx 32\text{–}36\,^\circ\text{C}$) & outdoor air evaporator pinch; MathWorks `simscape/TwoPhaseFluidRefrigerationExample` (R2026a), accessed 2026-12-27 |
