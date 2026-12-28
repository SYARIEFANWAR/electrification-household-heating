# models/house_thermal/

**Owner:** Role 1, House Thermal Modeler (`@R41ZzZ`). Others do not edit files here.

## Deliverables
- `house_v0_1.slx`: single-zone lumped RC thermal model in Simscape (M1, exported to **R2026a** for cross-release compatibility)
- `init_house_v01.m`: parameter & standalone constant-outdoor-temperature test initializer
- `build_house_v01.m`: programmatic Simscape builder (also exports `house_v0_1.slx` to R2026a when run on R2026b+)
- `test_house_v01.m`: standalone verification script (constant `T_amb` test, V2 steady-state & V3 time-constant checks, `check_interface` validation, and plot generation)
- `house_v1_0.slx`: detailed model — multilayer conduction, convection, radiation, thermal mass, infiltration *(planned for M2)*

## Must Follow
`docs/02-interface-contract.md`:
- **Physical Port:** `HeatIn` (Simscape Thermal Conserving Port, connected directly to the indoor air node)
- **Inputs:** `T_amb` (°C), `Q_solar` (W), `Q_int` (W)
- **Outputs:** `T_in` (°C), `Q_loss` (W, reported positive for heat leaving the house)
- **Solver & Units:** SI units (°C at interfaces via affine conversion, W for heat flow), variable-step `ode23t`, `MaxStep <= 60 s`, logged via `logsout`.

## Assumptions (v0.1 — Single-Zone Lumped RC)
Aligned with `docs/decision-log.md` (14 Dec 2026) and `models/integrated/init_stubs.m`:

| Parameter | Symbol | Value | Unit | Basis / Source |
|---|---|---:|---|---|
| Floor area | `floor_area_m2` | `100` | m² | Single-storey reference house (`docs/decision-log.md`) |
| Ceiling height | `ceiling_height_m` | `2.5` | m | Volume = 250 m³ (`docs/decision-log.md`) |
| Lumped overall heat-loss coefficient | `UA_house` | `150` | W/K | Equivalent envelope + infiltration conductance ($R_{\text{th}} = 1/UA \approx 6.67\times 10^{-3}\text{ K/W}$); matches baseline stub in `models/integrated/init_stubs.m` |
| Lumped thermal capacitance | `C_house` | `1.5e7` | J/K | Effective indoor air + interior walls/furnishings thermal inertia ($\tau = C/UA = 100\,000\text{ s} \approx 27.8\text{ h}$) |
| Initial indoor temperature | `T_init_house` | `18.0` | °C | Typical winter setback initial condition |

## How to Run (Fresh MATLAB Session)
From the `electrification household heating/` directory:
```matlab
addpath('models/house_thermal');
out = sim('house_v0_1');          % InitFcn auto-runs init_house_v01()
```
To run the full standalone verification & regenerate the validation plot:
```matlab
addpath('models/house_thermal', 'analysis');
res = test_house_v01();
```

## Version History
- **v0.1 (M1, Dec 2026):** Initial single-zone lumped RC Simscape model (`House_Thermal_v0_1` masked subsystem + standalone constant-`T_amb` test harness). Verified against analytical steady-state (V2), time-constant (V3), and `analysis/check_interface.m` (`Mode="house"`).

## Known Limitations (v0.1)
- Envelope conduction, convection, radiation, windows, and infiltration are lumped into a single equivalent conductance `UA`.
- Thermal mass is lumped into a single indoor thermal capacitance node (`T_mass` separate node will be added in `house_v1_0.slx` in M2).
- Standalone top-level harness uses a constant heat-input test source at `HeatIn`; closed-loop thermostat + heater integration happens in `models/integrated/` (M2–M3).
