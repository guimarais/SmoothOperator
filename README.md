# Smooth Operator

A small, playable prototype about operating a pressurized water reactor (PWR). Balance electricity production with plant stability through startup, changing grid demand, a pump fault, and shutdown.

Changes pushed to `main` are published automatically through GitHub Pages.

## Desktop game on the development branch

Open `desktop/project.godot` in Godot 4.5.1 and press F5. With Godot on your PATH, run `godot --path desktop` from the repository root. For standalone builds, install the matching export templates, create `desktop/build/` and use the Linux or Windows export preset.

Choose **Training** for a guided startup and shutdown or **Start campaign** to enter Coastal Station. Each shift starts online. Set your controls, then select **Start shift**. Use **Esc** to pause or resume. Follow the forecast and restore pump flow if the fault appears. Finish the three minutes online with 90% of requested energy delivered for a 100-credit bonus.

**Next shift** carries your plant settings and fuel forward in memory. **Retry shift** restores the starting snapshot after a trip. Running out of fuel returns you to campaign selection via **New campaign**. This milestone displays shift revenue and fuel consumption. Purchasing, personnel, persistent saves and additional chapters are planned in the [desktop roadmap](openspec/changes/pixel-art-career/tasks.md).

## HTML game

Play online at [guimarais.github.io/SmoothOperator](https://guimarais.github.io/SmoothOperator/) or open `prototype.html` in a modern browser. The game runs offline and needs no installation. Progress exists only in the current browser session.

- **Shift** — Complete a scored run, respond to a pump fault, and shut down safely.
- **Sandbox** — Experiment with demand, plant controls, and a simulated fault.
- **Practice** — Follow guided startup, fault, trip, and shutdown scenarios.

Use the control rods, coolant flow, and turbine load controls to manage the plant. The in-game **How to play** guide explains scoring and operating limits.

The simulation uses fictional values and simplified behavior for gameplay. It is not intended for real-world plant operation or training. See [GLOSSARY.md](GLOSSARY.md) for the game's terminology.
