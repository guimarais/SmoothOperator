<div align="center">

# ☢ Smooth Operator

**Keep the grid humming. Keep your cool.**

A pixel art reactor management game about operating a PWR, meeting demand, and building a nuclear fleet.

[Play in your browser](https://guimarais.github.io/SmoothOperator/) · [Desktop roadmap](openspec/changes/pixel-art-career/tasks.md)

![Smooth Operator's pixel art control room](docs/images/control-room.png)

</div>

## Take the controls

The desktop game puts you in charge of your own station, named Coastal Station by default. Operate the station directly through the role cards and clickable card regions and keyboard shortcuts beside the equipment. Click equipment to inspect its corresponding role, watch the gauges, restore a failed pump and finish the shift online.

Choose **Tutorial** to follow Alfredo’s eight operating lessons, **Educational mode** to explore reactor physics and plant systems, **Campaign** for a guided career, or **Free Play** for an open-ended power business. Campaign and Free Play each provide ten independent manual career slots and ten shared shift-end autosaves. Continue resumes the newest checkpoint of the most recently played career; Load Game selects a manual slot and Autosave History restores a previous shift. Free Play offers a starter PWR or an established staffed station, with a fleet start planned. Click the station name during handover to rename it. Press **Esc** to pause. Deliver at least 90% of requested energy for a bonus.

At handover, review profit and buy fresh fuel bundles immediately for 350 Ƒ each (700 Ƒ during an outage). Store up to three spare bundles per station. A fresh core lasts about six shifts; replace the oldest installed bundle during an outage and pay 10 Ƒ per spent bundle per subsequent shift for storage. Fuel consumption itself carries no additional charge. Your first profitable shift unlocks two upgrades. Choose the **Turbine follower** to link turbine load to the rods or **Efficiency** to use 20% less fuel. You can install one per handover.

At a planned outage, open **Equipment** to upgrade the reactor vessel, steam generator or switchyard. The turbine efficiency purchase remains available at handover. New hardware is highlighted in the plant view. Higher grid demands arrive from shift seven.

At handover, open **Personnel** to hire Apprentices for all six roles. Experienced employees qualify for Senior and Master promotion courses. Choose manual assistance or autonomous control independently for each role. Wages appear in the shift report, and use Save Game between shifts to retain management decisions. Completed and failed shifts automatically enter the mode’s autosave history.

## Play

**Desktop** · Open [desktop/project.godot](desktop/project.godot) in Godot 4.5.1 and press **F5**, or run from the repository root:

```sh
godot --path desktop
```

**Mobile** · Android test APK, Google Play AAB, and iOS export instructions are in the [mobile build guide](docs/mobile-builds.md).

**Browser** · [Play online](https://guimarais.github.io/SmoothOperator/). The [original prototype](https://guimarais.github.io/SmoothOperator/prototype.html) remains available separately. Browser saves are stored locally; clearing site data or using private browsing can remove or prevent them.

## What's next

The desktop edition is in early development. Fleet expansion, reactor transfers and additional campaigns are planned. Follow the [development roadmap](openspec/changes/pixel-art-career/tasks.md) and browse the [game design](openspec/changes/pixel-art-career/design.md).

The reactor model uses fictional values and simplified behaviour for gameplay.

## Development

See the [branching and delivery workflow](docs/branching.md) for contributing, OpenSpec changes and releases.

To export the browser game locally, install Godot 4.5.1 and its matching Web export templates, then run:

```sh
mkdir -p desktop/build/web
godot --headless --path desktop --editor --import --quit
godot --headless --path desktop --export-release Web build/web/index.html
python3 -m http.server --directory desktop/build/web 8000
```

Open `http://localhost:8000/`. The `Browser game` GitHub Actions workflow builds pull requests and publishes pushes to `main`. Configure the repository's Pages source as **GitHub Actions** before deployment. The published root serves the Godot game and retains `prototype.html`.
