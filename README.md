# MRemake — Original Open-World Narrative Prototype

A clean-start Godot 4 project for an original mid-century open-world narrative game. It uses original characters, locations, writing, and systems.

## Current status

**Milestone 003 — First mission loop.** The player can begin a neighborhood favor with Nico, inspect the community noticeboard, and return to Nico to complete the objective chain. A journal panel tracks the current objective.

This remains an early prototype. Godot runtime validation is pending.

## Open the project

1. Install Godot 4.4 or newer.
2. Clone or download this repository.
3. Import the folder containing `project.godot`.
4. Run the main scene.

## Controls

- WASD — move
- Mouse — look
- Shift — sprint
- Space — jump
- E — interact with residents and objects
- J — toggle mission journal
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
- [ ] 004 — vehicle traversal prototype
- [ ] 005 — enterable interiors and save system
- [ ] 006 — expanded district, ambience, and optimization

## Validation

Source references and GitHub read-back are checked before each milestone is reported. A successful commit does not imply the project has launched in Godot; runtime status is reported separately.

See [CHANGELOG.md](CHANGELOG.md) and [DEVELOPMENT_STATUS.md](DEVELOPMENT_STATUS.md).
