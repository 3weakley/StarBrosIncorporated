# Hybrid RTS Survivor: prototype design (draft 1)

Working title. A StarCraft-style base on a big map, plus Vampire Survivors-style auto-attacking, waves, XP and level-up choices.
Made by Eddie and his son. Fun first; a commercial release is possible later.

Engine: **Godot 4.8 stable** (released Dec 10, 2026), **GDScript only**, top-down 2D.

---

## 1. Core gameplay loop (one 12-minute run)

**The big decision every minute:** *Do I stay home and protect the base, or go out and fight where the XP is?*

- The **hero** moves with WASD and auto-shoots the nearest enemy. Kills drop **XP orbs**, which you have to walk over.
- **Workers** gather **minerals** on their own and bring them back to the **Base**.
- Minerals buy **workers** (more income), a **Barracks** (soldiers) and **Turrets** (defense).
- **Waves** come from different edges and corners of the map and head for the base. Later waves hit two sides at once.
- Level-ups pause the game and offer **3 upgrade choices**.
- Soldiers either **follow the hero** or **guard the base** (F key). That's the RTS positioning layer.

Gather, build, defend, go out for XP, level up, and get ready for a bigger wave from a new direction.

### Minute-by-minute pacing sketch

| Time | What happens | What the player learns / feels |
|---|---|---|
| 0:00–0:20 | Start with the hero, 2 workers and 60 minerals. Workers head to the 4 nearby patches. | Move around, watch workers gather. |
| 0:20 | **Wave 1**: 5 enemies from the north. | First auto-attack kills and XP orbs. |
| ~1:10 | **Wave 2**: east side. | Waves come from different sides. |
| ~1:30 | Enough minerals for a **Barracks** (60). Train soldiers (E). | First production decision. |
| 2:05 / 3:00 | Waves 3–4 from the west and south. | Go out to meet waves, or stay near base? |
| ~3:30 | First **Turret** (40) near a mineral patch or choke. | Positioning defenses. |
| 4:00 | **Wave 5**: north + south at once. | Split attention. Use F to leave soldiers guarding. |
| 5:00–6:00 | Waves 6–7: east+west, then NE+SW corners. Outer patches get threatened. | Protect the economy, not just the base. |
| 7:00 | **Wave 8**: all sides. | Power fantasy check: is the build working? |
| 8:00–9:00 | Waves 9–10, tougher enemies (1.7–1.9x HP). | Upgrades start to feel strong. |
| 10:30 | **Wave 11, final**: 60 enemies from all sides. | Last stand. |
| ~11–12 | Win when the last enemy dies. | Victory screen, R to replay. |

Target: about 8–12 level-ups per run.

---

## 2. Minimal viable feature set (prototype)

| Area | In the prototype |
|---|---|
| Hero | 1 hero: WASD movement, auto-attack nearest enemy in range, HP. |
| Units | **Worker** (auto gather and return) and **Soldier** (auto fight, follows hero or guards base). |
| Structures | **Base** (drop-off, trains workers, lose if destroyed), **Barracks** (60, trains soldiers), **Turret** (40, auto-shoots). Buildings appear instantly. |
| Resources | One resource: minerals. Patches hold 500 and shrink as they're mined. Outer patches are richer in risk, not value, for now. |
| Waves | 11 waves from 8 spawn points (N, E, S, W and 4 corners), defined in `WaveData` files. |
| XP / leveling | XP orbs, level curve `5 + 3*level`, 9 upgrades in `UpgradeData` files, 3 random choices. |
| Camera | Follows the hero. Space switches to free RTS pan (screen edge or middle-mouse drag). Wheel zooms. |
| **Win** | The final wave has spawned and no enemies are left. |
| **Lose** | The Base is destroyed, or the hero dies. |

**Not in the prototype:** fog of war, tech trees, multiple hero weapons, bosses with abilities, sound, art, menus, co-op, mods, saving.

---

## 3. Godot project structure

```
project/
  project.godot          settings, input map, GameState autoload, physics layer names
  scenes/
    main.tscn            the map: base, nodes, spawn points, hero, workers, camera, waves, UI
    hero.tscn  worker.tscn  soldier.tscn  enemy.tscn  xp_orb.tscn
    resource_node.tscn  base.tscn  barracks.tscn  turret.tscn
  scripts/
    game_state.gd        AUTOLOAD: mineral bank, XP/level, upgrade bonuses, army stance
    player_hero.gd  rts_camera.gd  worker.gd  resource_node.gd
    production_building.gd   (Base and Barracks both use it)
    combat_unit.gd  turret.gd  enemy.gd  xp_orb.gd
    wave_manager.gd  wave_data.gd  upgrade_data.gd  main.gd
  resources/
    waves/wave_01.tres ... wave_11.tres
    upgrades/*.tres      9 upgrades
  ui/
    hud.tscn + hud.gd
    upgrade_picker.tscn + upgrade_picker.gd
```

**Mod-friendly later:** waves, upgrades, and (later) units and buildings are data files (`.tres` Resources). A mod can add a new wave or upgrade by adding a file, without touching code. A Godot Mod Loader integration can come after the prototype is fun.

Groups used: `hero`, `workers`, `soldiers`, `player_team`, `enemies`, `buildings`, `base`, `resource_nodes`, `spawn_points`, `xp_orbs`.

---

## 4. Key systems, in build order

1. **Movement and camera.** Hero WASD, camera follow, Space free-pan, edge/drag pan, zoom. *Done in the kit.*
2. **Resource nodes and workers.** Patches, worker loop (seek, mine, return), mineral bank. *Done.*
3. **Unit production and building.** Select the Base and press Q for a worker. B or T, then click, places a Barracks or Turret. Select the Barracks and press E for a soldier. *Done.*
4. **Combat.** Hero auto-attack, soldier AI, turret, enemy AI (base by default, hero if close). *Done.*
5. **Wave manager.** Timed waves from chosen spawn points, growing counts and HP. *Done.*
6. **XP, leveling and upgrade UI.** Orbs, level-ups, pause with 3 choices. *Done.*
7. **HUD, win and lose.** *Done.*
8. **Next: playtest and tune numbers.** Then add juice (hit flashes, sounds), art, and a second enemy type.

---

## 5. Milestones

| # | Milestone | Done when |
|---|---|---|
| M0 | Open the kit and run it (see SETUP.md). | The game starts and the hero moves. |
| M1 | Play a full run together and write down 3 things that were fun and 3 that were boring. | Notes exist. |
| M2 | Tune the numbers: wave sizes and timing, costs, XP curve, hero HP. | A first run is winnable but tense, about 12 min. |
| M3 | Give it feedback: hit flashes, simple sounds, damage numbers, enemy death pop. | Hits feel good. |
| M4 | Add a second enemy type (fast weak, or big slow) through a WaveData `enemy_scene`. | Waves feel different from each other. |
| M5 | Placeholder art pass (free asset pack or drawn shapes), and a main menu. | It looks like a game. |
| M6 | Decide on co-op, fog of war and hero gathering (see questions). | Decisions written here. |
| Later | Mod support, more maps, meta-progression between runs. | |

---

## 6. Open design questions (with suggested defaults)

| Question | Suggested default | Why |
|---|---|---|
| 2D or 3D? | **Top-down 2D.** | Fastest to build, easiest art, easiest for a kid to edit. SC2 is 3D, but the gameplay reads fine in 2D. |
| Camera perspective and zoom? | Top-down, slight zoom-out (start at 1.0, zoom 0.4–1.6 with the wheel). Show about 1 screen of a map roughly 3x3 screens big. | You can see threats coming but the map stays explorable. |
| Art style? | Simple flat shapes first (current kit), then a free pixel or vector pack with a bold outline. Let the son pick. | Don't block fun on art. Ownership helps. |
| Single-player or co-op? | **Single-player first.** Design so local co-op (second hero on a gamepad) can be added later. | Co-op doubles input, camera and UI work. |
| Does the hero gather, or only workers? | **Only workers gather.** The hero fights and collects XP. | Keeps the roles clear: hero = survivor, workers = RTS economy. |
| Fog of war? | **No fog of war** in the prototype. Maybe later as an upgrade or mode. | Waves from off-screen edges already create tension, and fog adds UI and AI work. |
| Does the hero dying end the run? | **Yes**, for now. Alternative: the hero respawns at the base after 10 s. | Makes hero positioning matter. Respawn is kinder for younger players. |
| Can you command units directly (select and right-click)? | **No.** Use the Follow/Guard stance (F) only. | Keeps the controls survivor-simple. Add rally points later if wanted. |
| Build times? | **Instant** buildings, units train in 4–5 s. | Prototype pacing. SC2-style build times can come later. |
| Run length? | **About 12 minutes**, 11 waves. | Fits the 10–15 minute goal. |
| One resource or two? | **One (minerals).** | Fewer decisions to balance at first. |

---

## 7. Known prototype limits

- Enemies, workers and soldiers don't avoid each other (no separation), so they can overlap.
- Finding the nearest enemy loops over all enemies. That's fine for a few hundred, but switch to area checks if there are thousands.
- Balance is a first guess and hasn't been tuned by a human player yet.
