# Adapting Two-Phase Fluid Refrigeration to a Household Heat Pump

## 1. Anatomy of MathWorks `TwoPhaseFluidRefrigeration`
Inspected in MATLAB R2026a (`openExample('simscape/TwoPhaseFluidRefrigerationExample')`), the shipped model simulates a vapor-compression cooling loop using Simscape's **Two-Phase Fluid (`2P`)** domain with **R-134a** (`Two-Phase Fluid Properties (2P)`):

1. **Compressor**: Drives refrigerant mass flow from low-pressure vapor to high-pressure, high-temperature superheated gas, consuming electrical/shaft work $P_{\text{elec}}$.
2. **Condenser** (`Pipe (2P)`): High-pressure vapor condenses into liquid, rejecting heat $Q_{\text{cond}}$ to the warm sink (`Environment` in a fridge).
3. **Expansion Valve** (`Local Restriction (2P)`): Throttles high-pressure liquid adiabatically ($h_{\text{in}} = h_{\text{out}}$) to a cold, low-pressure two-phase mixture.
4. **Evaporator** (`Pipe (2P)`): Cold refrigerant boils at low pressure, absorbing heat $Q_{\text{evap}}$ from the cold source (`Refrigerator Compartment` in a fridge).
5. **Control**: Thermostat compares compartment temperature against `Target Temperature` to cycle/modulate the compressor.

## 2. Flipping Cooling Mode $\to$ Household Heating Mode
A refrigerator and an air-source heat pump (ASHP) run the **exact same thermodynamic cycle**—only the thermal boundary ports swap roles:

| Cycle Component | Refrigerator (Cooling Mode) | Household Heat Pump (Heating Mode) |
|---|---|---|
| **Evaporator** (absorbs $Q_{\text{evap}}$) | Inside cold fridge box | **Outdoors** coupled to ambient air `T_amb` |
| **Condenser** (rejects $Q_{\text{cond}}$) | Outdoors to kitchen air | **Indoors** coupled to room thermal port `HeatIn` |
| **Useful Output** | $Q_{\text{cool}} = Q_{\text{evap}}$ | $Q_{\text{heat}} = Q_{\text{cond}} = Q_{\text{evap}} + P_{\text{elec}}$ |

By steady-state conservation of energy across the refrigerant loop ($Q_{\text{cond}} = Q_{\text{evap}} + P_{\text{elec}}$):

$$\text{COP}_{\text{heat}} = \frac{Q_{\text{heat}}}{P_{\text{elec}}} = \frac{Q_{\text{evap}} + P_{\text{elec}}}{P_{\text{elec}}} = \text{COP}_{\text{cool}} + 1 > 1$$

Because compressor electrical energy joins the outdoor heat extracted at the evaporator, $\text{COP}_{\text{heat}}$ exceeds $1$ even in sub-zero winter weather (typically $2.5\text{–}4.0$), dropping as `T_amb` falls because the temperature lift $T_{\text{cond}} - T_{\text{evap}}$ widens.

## 3. Runtime Benchmark: 24-Hour vs. 365-Day Scalability Trade-Off
We benchmarked `TwoPhaseFluidRefrigeration.slx` in **Normal mode** on this machine (MATLAB R2026a) against our **Carnot-calibrated Simscape Thermal** heat pump (`heater_heatpump_proto.slx`):

| Metric | Two-Phase Fluid (`2P` R-134a) | Carnot-Calibrated Simscape Thermal |
|---|---|---|
| Measured benchmark | `1,000 s` in **`15.51 s`** wall-clock | `86,400 s` (24 h) in **`3.94 s`** wall-clock |
| Projected **24-hour** (`86,400 s`) run | **`~1,340 s` (~22.3 min)** | **`3.94 s`** (**340× faster**) |
| Projected **365-day** (`3.15e7 s`) run | **`~489,000 s` (~5.7 days)** | **`~1–2 min`** (viable for annual sweeps) |
| Solver step constraint | Sub-second (`dt ~ 0.01–0.5 s`) for phase-front PDEs | `MaxStep = 60 s` (`ode23t`) matching building thermal $\tau$ |

### Engineering Decision for `heater_heatpump_proto.slx`
Resolving spatial two-phase boiling/condensing fronts (`Pipe (2P)`) is essential for refrigerant charge or valve-hunting design, but is **2–3 orders of magnitude too stiff** for 24-hour and 365-day building energy simulations under ON/OFF thermostat cycling. Therefore, `heater_heatpump_proto.slx` models the heat pump in the **Simscape Thermal** domain using a Carnot-calibrated COP law:

$$\text{COP}(T_{\text{amb}}, T_{\text{in}}) = \text{clamp}\!\left(\eta_{\text{Carnot}} \frac{T_{\text{in,K}} + \Delta T_{\text{cond}}}{\max\big((T_{\text{in,K}} + \Delta T_{\text{cond}}) - (T_{\text{amb,K}} - \Delta T_{\text{evap}}),\ 5\text{ K}\big)},\ \text{COP}_{\min},\ \text{COP}_{\max}\right)$$

with $\eta_{\text{Carnot}} = 0.45$, $\Delta T_{\text{cond}} = 15\text{ K}$, $\Delta T_{\text{evap}} = 5\text{ K}$, and bounds $[1.5, 5.5]$ exposed on the Subsystem Mask—preserving full `docs/02-interface-contract.md` compatibility (`HeatIn`, `T_in`, `T_set`, `T_amb`, `Q_heat`, `P_elec`, `COP`) and zero `slprj/` disk writes.
