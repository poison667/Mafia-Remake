# MRemake — Original Open-World Narrative Prototype

A clean-start Godot 4 project for an original mid-century open-world narrative game. It uses original characters, locations, writing, and systems.

## Current status

**Milestone 005 — Enterable diner interior and save/load.** The street now has an interactable diner entrance leading to a furnished interior blockout and a return portal. F5 saves the player transform, mission progress, completed count, and cash; F9 restores them from a local JSON save. The Compatibility renderer and lightweight procedural geometry remain in use.

This remains an early prototype. Godot runtime validation is pending.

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
- Each milestone is committed with a changelog and validation notes.

## Roadmap

- [x] 001 — clean project foundation and first street blockout
- [x] 002 — NPC dialogue and interaction framework
- [x] 003 — first mission loop and objective journal
- [x] 004 — basic enter/exit vehicle traversal
- [x] 005 — enterable diner interior and local save/load
- [ ] 006 — expanded district, ambience, and optimization

## Validation

Source references and GitHub read-back are checked after milestone commits. A successful commit does not imply the project has launched in Godot; runtime status is reported separately.

See [CHANGELOG.md](CHANGELOG.md) and [DEVELOPMENT_STATUS.md](DEVELOPMENT_STATUS.md).
