# MRemake — Original Open-World Narrative Prototype

A clean-start Godot 4 project for an original mid-century open-world narrative game. It takes broad inspiration from classic crime dramas while using original characters, locations, writing, and systems.

## Current status

**Milestone 001 — Foundation scaffold.** This repository is being rebuilt cleanly as a modular Godot project. The first milestone establishes project settings, a procedural street blockout, a third-person character controller, interaction handling, and a minimal HUD.

This is an early prototype foundation, not a finished game. Runtime validation requires Godot 4.4+.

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
- E — interact
- Escape — release/capture mouse

## Design principles

- Original setting, characters, dialogue, and missions.
- Modular GDScript systems and data-driven content.
- Godot Compatibility renderer for modest hardware.
- Non-graphic narrative presentation.
- Each milestone is committed with a changelog and validation notes.

## Roadmap

- [x] 001 — clean project foundation and first street blockout
- [ ] 002 — NPC dialogue and interaction framework
- [ ] 003 — mission framework and objective tracking
- [ ] 004 — vehicle traversal prototype
- [ ] 005 — enterable interiors and save system
- [ ] 006 — expanded district, ambience, and optimization

## Validation

Static project checks are performed before commits. A successful GitHub commit does not imply that the project has been launched in Godot; runtime status is reported separately.

See [CHANGELOG.md](CHANGELOG.md) and [DEVELOPMENT_STATUS.md](DEVELOPMENT_STATUS.md).
