# StarBros Incorporated: original project brief (spec)

This is the brief Eddie wrote on Dec 14, 2026 that started the project. The plan that answers it is [DESIGN.md](../DESIGN.md), and [SETUP.md](../SETUP.md) covers opening and running the prototype.

## The game

A new indie game: a hybrid of StarCraft 2 (base-building, resource gathering, unit production, strategic map movement) and survivor / bullet-heaven games like Vampire Survivors and Brotato (auto-attacking, endless or timed waves, XP and leveling, roguelite upgrades).

## Decisions already made

- **Engine:** Godot (latest stable), GDScript preferred so a parent-and-son team can work in it. Free/MIT, no royalties, good modding potential later.
- **Goal:** a fun project to build together first; a commercial release later if it feels good. Start small.
- **Map feel:** a larger explorable map than pure survivors games, so the player and units move around more like StarCraft, with resource nodes, positioning, and pressure from waves in different areas.
- **Mods:** future-friendly for mods (Godot Mod Loader style), but not in the first prototype.

## What the first plan had to deliver

1. A clear core gameplay loop for a 10 to 15 minute first playable run (one map, limited structures and units).
2. A minimal viable feature set for a prototype: player hero, 1 or 2 unit types, 2 or 3 buildable structures, resource gathering, wave spawning, simple upgrade choices on level-up.
3. A basic Godot project structure (scenes, scripts, resources) and the key systems to build first: movement and camera, resource nodes, unit production, wave manager, simple upgrade UI.
4. Starter GDScript or high-level architecture for the most important systems (player controller with camera, resource collector, wave spawner).
5. Recommended next steps and open design questions to decide early (art style, camera zoom, single-player vs co-op, and so on).
6. Notes, code and a short design doc saved so we can iterate.

## Guiding rules

- Keep scope tight so a small team (or one person plus AI help) can get something playable quickly.
- Focus on fun and the hybrid identity rather than perfect polish.
