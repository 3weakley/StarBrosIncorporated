# Setup: open and play the prototype

All the scenes are already built and saved as `.tscn` files, so you don't have to put anything together by hand.
You only need to open the project and press Play.

## 1. Install Godot

1. Go to https://godotengine.org/download and download **Godot 4.8** (or newer 4.x stable), the normal version, **not** the .NET / C# version.
2. Unzip it. Godot is a single program, so there's nothing to install. Double-click it to open the **Project Manager**.

## 2. Open the project

1. Copy the `project` folder to your computer, for example to `Documents/hybrid-rts-survivor/project`.
2. In the Project Manager click **Import**, browse to `project/project.godot`, and click **Import & Edit** (or **Open**).
3. The first time, Godot scans the files for a few seconds. That's normal.

## 3. First test

1. Press **F5** (or the ▶ Play button at the top right). The main scene `scenes/main.tscn` starts.
2. You should see:
   - a dark green map with a grid, a blue square **Base** in the middle,
   - a blue triangle **hero** below the base, and 2 yellow **workers**,
   - cyan **mineral patches** around the base. The workers walk to them and carry minerals back.
3. After about 20 seconds, "Wave 1: Scouts from the north" appears and red diamonds walk down toward the base.

### Controls

| Key | What it does |
|---|---|
| **W A S D** or arrow keys | Move the hero. The hero shoots the nearest enemy by itself. |
| **Space** | Switch the camera between following the hero and free RTS mode. |
| Mouse at the screen edge, or hold the **middle mouse button** and drag | Pan the camera (free mode). |
| **Mouse wheel** | Zoom in and out. |
| **Left-click** a building | Select it (a green ring appears). The Base starts selected. |
| **Q** | Train a worker (25 minerals), with the Base selected. |
| **B**, then left-click | Place a Barracks (60). |
| **E** | Train a soldier (40), with a Barracks selected. |
| **T**, then left-click | Place a Turret (40). |
| **Esc** or right-click | Cancel placing a building. |
| **F** | Army stance: soldiers follow the hero, or guard the base. |
| **1 2 3** or click | Pick an upgrade when you level up (the game pauses). |
| **R** | Play again after winning or losing. |

Build only inside the faint blue circle around the base, and not on top of other buildings or mineral patches.

## 4. Things to try and check

- Workers bring minerals back, and the **Minerals** counter goes up.
- Killing enemies drops green **XP orbs**. Walk over them to level up, and the upgrade picker appears.
- Waves come from different sides as time goes on. Watch the wave names.
- You **win** when the final wave (about 10:30) is gone. You **lose** if the Base or the hero dies.

## 5. Easy things to change (good first coding jobs)

- **Wave size and timing:** open `resources/waves/wave_03.tres` and change `count` or `start_time` in the Inspector.
- **New upgrade:** right-click `resources/upgrades/damage.tres`, choose **Duplicate**, rename it, change its values, then open `scenes/main.tscn`, select **UpgradePicker**, and add the new file to its **Upgrades** list.
- **Hero speed or damage:** open `scenes/hero.tscn`, select the Hero node, and edit the values in the Inspector.
- **Costs:** select the Base or Barracks in their scenes to change `unit_cost` and `train_time`. Building costs are on the Main node in `main.tscn`.

## 6. If you ever need to rebuild a scene by hand

Every scene follows this pattern. Each one has a root node with its script attached, a `Polygon2D` named **Body** for the placeholder shape, and a `CollisionShape2D` where needed.

| Scene | Root node | Children |
|---|---|---|
| hero.tscn | CharacterBody2D `Hero` + player_hero.gd | Polygon2D `Body`, CollisionShape2D (circle r 14) |
| worker.tscn | CharacterBody2D `Worker` + worker.gd | Polygon2D `Body`, Polygon2D `Bag` (hidden), CollisionShape2D |
| soldier.tscn | CharacterBody2D `Soldier` + combat_unit.gd | Polygon2D `Body`, Polygon2D `Gun`, CollisionShape2D |
| enemy.tscn | CharacterBody2D `Enemy` + enemy.gd | Polygon2D `Body`, CollisionShape2D. Set **Xp Orb Scene** = xp_orb.tscn |
| xp_orb.tscn | Area2D `XPOrb` + xp_orb.gd | Polygon2D `Body` |
| resource_node.tscn | StaticBody2D `ResourceNode` + resource_node.gd | Polygon2D `Body`, CollisionShape2D |
| base.tscn / barracks.tscn | StaticBody2D + production_building.gd | Polygon2D `Body`, Marker2D `SpawnPoint`, CollisionShape2D. Set **Unit Scene** (worker or soldier) and the other exported values |
| turret.tscn | StaticBody2D `Turret` + turret.gd | Polygon2D `Body`, Polygon2D `Barrel`, CollisionShape2D |
| hud.tscn | CanvasLayer `HUD` + hud.gd | Top/Minerals, Top/Timer, Top/Level, Top/XPBar, Bottom/HeroHP, Bottom/BaseHP, Bottom/Stance, WaveLabel, Message, Help, EndPanel/EndLabel |
| upgrade_picker.tscn | CanvasLayer `UpgradePicker` + upgrade_picker.gd | Dim, Panel/VBox/Title, Choice1–3 (Buttons) |
| main.tscn | Node2D `Main` + main.gd | Buildings/Base, ResourceNodes/*, SpawnPoints/* (Marker2D in group `spawn_points`), Units/Hero, Units/Worker1–2, Camera (rts_camera.gd), WaveManager (wave_manager.gd), HUD, UpgradePicker, BuildGhost (Polygon2D) |

The child names must match, because the scripts find them with `$Body`, `$Bag` and `$SpawnPoint`.
The autoload **GameState** (`scripts/game_state.gd`) is set in Project Settings, under Globals, on the Autoload tab.

## 7. Troubleshooting

- **Red errors in the Output panel:** read the file name and line. Usually a child node was renamed.
- **"Identifier not found: GameState":** the autoload is missing. Add `scripts/game_state.gd` as an autoload named `GameState`.
- **No waves:** check that the Marker2D spawn points are in the group `spawn_points`, and that WaveManager has waves and a Default Enemy Scene.
