## Context
The current eight lessons mix tutorial-only buttons with actual gameplay and completion is not persisted. The screen lesson must permit actual interaction and keep a training scenario independent of career saves.

## Decisions
Use ten individually selectable lessons: screen, reactor, coolant, turbine, events, crew, handover and fuel, guided shift, startup and shutdown. Instruction highlights and gates the relevant real control, including keyboard and touch, while unrelated actions are blocked. Read-only indicators require acknowledgement. Training state prevents career losses and allows retries. Record completion independently of career saves. A guided shift uses predictable demand and events. Startup and shutdown are separate from normal online shifts.

Display a marker on each operating-role bar for the safe steady-state combination in 5% increments. Maximize delivered output without exceeding demand, then minimize fuel and coolant use and adjustment distance. Calculate from demand, equipment, crew assistance, faults and active event effects, without reacting to transient temperatures or settings alone. Indicate when demand is unattainable. Teach the markers in the tutorial.
