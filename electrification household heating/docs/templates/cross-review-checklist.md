# Cross-Review Checklist (Reviewer Must NOT Be the Author)

**Reviewed item:** [file / PR]  **Reviewer:** [ ]  **Turnaround:** 48 hours

## Physics and Units
- [ ] Units match the interface contract (SI, °C at interfaces)
- [ ] Heat-flow sign convention is correct (positive = entering room)
- [ ] No energy appears from nowhere (rough energy balance check passes)
- [ ] Parameters are realistic (U-values, `C`, COP within expected ranges)

## Technical
- [ ] Model runs from a fresh MATLAB session
- [ ] Required exposed parameters are in the block mask
- [ ] Logged signals match contract names verbatim
- [ ] Solver is stable, no suspicious algebraic loop warnings

## Documentation
- [ ] Assumptions documented (folder README or decision log)
- [ ] Result plot or summary numbers attached

## Reviewer Notes
- 
