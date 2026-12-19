# MRemake — Original Open-World Narrative Prototype

A clean-start Godot 4 project for an original mid-century open-world narrative game. It uses original characters, locations, writing, and systems.

## Current status

**Milestone 004 — Basic vehicle traversal.** A parked sedan can be entered and exited. While driving, WASD controls acceleration, reverse, and steering; Space acts as a brake. The vehicle uses a lightweight CharacterBody3D controller and the Compatibility renderer.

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
- E — interact; enter or exit the car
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
- [x] 004 — basic enter/exit vehicle traversal
- [ ] 005 — enterable interiors and save system
- [ ] 006 — expanded district, ambience, and optimization

## Validation

Source references and GitHub read-back are checked before each milestone is reported. A successful commit does not imply the project has launched in Godot; runtime status is reported separately.

See [CHANGELOG.md](CHANGELOG.md) and [DEVELOPMENT_STATUS.md](DEVELOPMENT_STATUS.md).
