# StarBros Incorporated

StarBros Incorporated is a top-down 2D hybrid of StarCraft-style base building, resource gathering, and unit production with Vampire Survivors / Brotato-style auto-attack, timed waves, and XP level-up upgrades. Gather minerals, train an army, hold the base, and pick upgrades as the waves get harder.

## Requirements

- [Godot 4.8](https://godotengine.org/download) stable, the standard build (not the .NET / C# version)

## Open and play

1. In the Godot Project Manager, click **Import**.
2. Select `project/project.godot`.
3. Press **F5** or the **Play** button.

## Controls

| Key | Action |
|---|---|
| **W A S D** | Move the hero. The hero auto-attacks. |
| **Q** | Train a worker at the Base (25 minerals). |
| **B** | Place a Barracks (60 minerals). |
| **E** | Train a soldier (40 minerals). |
| **T** | Place a Turret (40 minerals). |
| **F** | Toggle soldier stance between Follow and Guard. |
| **1 2 3** | Pick a level-up upgrade. |
| **R** | Restart after a win or loss. |

Placement, camera, and selection details are in [SETUP.md](SETUP.md).

## Headless smoke test

`tools/smoke_test.gd` extends `SceneTree` and loads `res://scenes/main.tscn`. Godot has to import the project once so `class_name` types such as `WaveData` and `UpgradeData` are registered; opening the project does that, or you can run:

```bash
godot --headless --path project --import
```

Then, from the repository root:

```bash
godot --headless --path project --script ../tools/smoke_test.gd
```

`--path project` is the Godot project. The script path is relative to that folder, which is where `tools/smoke_test.gd` sits.

## Repository layout

```
DESIGN.md     prototype design
SETUP.md      how to open, play, and tweak the project
docs/SPEC.md  original project brief
tools/        headless smoke test (smoke_test.gd)
project/      Godot 4.8 project
  scenes/     gameplay scenes
  scripts/    GDScript
  ui/         HUD and upgrade picker
  resources/  wave and upgrade data
```

## Docs

- [docs/SPEC.md](docs/SPEC.md) — original brief / spec
- [DESIGN.md](DESIGN.md) — plan: core loop, MVP, build order, milestones, open questions
- [SETUP.md](SETUP.md) — setup and playtest guide
