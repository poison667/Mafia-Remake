# MRemake — Original Open-World Narrative Prototype

A clean-start Godot 4 project for an original mid-century open-world narrative game. It uses original characters, locations, writing, and systems.

## Current status

**Milestone 007 — Pedestrian routines and district activity.** Four lightweight residents now walk looping routes along both sidewalks, pause at route points, turn as they move, and respond to E-key conversations. The previous streetscape, diner, and save system remain in place. The system uses simple meshes and no navigation server or animated rigs.\n\n**Milestone 006 — District streetscape and atmosphere.** The central road now has asphalt, dashed center markings, sidewalks, a diner approach pad, street lamps, and benches. A lightweight atmosphere controller adds a procedural dusk sky, ambient sky lighting, filmic tonemapping, and subtle distance fog. These additions use simple geometry and a small number of lights to stay suitable for modest hardware.

The previous diner interior and F5/F9 save system remain in place. This is still an early prototype; Godot runtime validation is pending.

## Open the project

1. Install Godot 4.4 or newer.
2. Clone or download this repository.
3. Import the folder containing `project.godot`.
4. Run the main scene.

## Controls

- WASD — walk; while driving, accelerate/reverse/steer
- Mouse — look
- Shift — sprint on foot
- Space — jump on foot; brake while driving
- E — interact; enter/exit the car; enter/exit the diner
- J — toggle mission journal
- F5 — save game to `user://mremake_save.json`
- F9 — load the local save
- Escape — release mouse; click to recapture

## Design principles

- Original setting, characters, dialogue, and missions.
- Modular GDScript systems and data-driven content.
- Godot Compatibility renderer for modest hardware.
- Non-graphic narrative presentation.
- Prefer reusable low-cost geometry over high-poly assets.
- Each milestone is committed with a changelog and validation notes.

## Roadmap

- [x] 001 — clean project foundation and first street blockout
- [x] 002 — NPC dialogue and interaction framework
- [x] 003 — first mission loop and objective journal
- [x] 004 — basic enter/exit vehicle traversal
- [x] 005 — enterable diner interior and local save/load
- [x] 006 — streetscape details and visual atmosphere
- [x] 007 — pedestrian routines and district activity\n- [ ] 008 — district expansion and richer world interactions

## Validation

Source references and GitHub read-back are checked after milestone commits. A successful commit does not imply the project has launched in Godot; runtime status is reported separately.

See [CHANGELOG.md](CHANGELOG.md) and [DEVELOPMENT_STATUS.md](DEVELOPMENT_STATUS.md).
