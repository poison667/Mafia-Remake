# MRemake — Visual Foundation and Environment Direction

## Decision

Geographic expansion is paused until the existing playable district reaches a coherent visual and gameplay baseline. Existing missions, social systems, shops, transit, save data, and district connections are retained as project content; they are not proof that the presentation is finished.

## Existing-map research

The project needs a mid-century American-inspired town, not a generic modern city. The following public assets were reviewed:

- **Retro Town Buildings Low Poly 3D (Kayque Rotondo)** — 71 GLB models, including 11 assembled 36 × 36 m city blocks, 19 lots, houses, shops, street props and rural-town pieces. CC0 1.0. It has a retro 64-bit console look and rally-related signage/brands, so it is useful as a reference or selective source of geometry, but it is not a period-authentic Empire Bay map. Source: https://github.com/kayquer/retro-town-buildings-low-poly-3d
- **Algriffin Urban District free sample** — assembled 140 × 140 m modern town sample with four blocks, roads, houses, shops, bank and petrol station; GLB and Blender scene; reported Godot 4.8 testing. Its contemporary style makes it unsuitable as the final Empire Bay map. Source: https://alstory-studio.itch.io/algriffin-urban-district-free
- **Quaternius Downtown City MegaKit** — 300+ modular Boston/NYC-style pieces, seven example buildings, GLB/FBX/OBJ and CC0 1.0. The source version includes Godot projects, but the pack is modular rather than a complete ready-made playable map. Source: https://quaternius.itch.io/downtown-city-megakit

### Map conclusion

No reviewed free assembled map is a direct match for a mid-century Empire Bay. The existing 360 × 360 world layout and its connected rural districts remain the canonical geography for now. The art direction should move toward a grounded, stylized 1940s city: brick and stone façades, period shopfronts, cornices, recessed windows, fire escapes, timber interiors, muted materials, street-level clutter and coherent street proportions. Avoid mixing visibly modern buildings into the core district.

## Visual foundation implemented in this milestone

- Replaced the player capsule render with a lightweight humanoid silhouette assembled from low-poly meshes.
- Added reusable character_visual.gd for the player, stationary NPCs and pedestrians.
- Added simple limb swing driven by actor horizontal velocity; this is deliberately not a skeletal animation system.
- Preserved the existing collision capsules, interaction groups, dialogue signals, movement controller, camera, and save compatibility.
- Kept materials procedural and renderer-compatible; no external textures or large binary dependencies.

## Performance and scale

- Keep Godot Compatibility renderer.
- Keep character visuals below roughly 20 mesh parts each and avoid real-time shadows on every small prop.
- Use LOD or simplified distant silhouettes as density increases.
- Maintain the current world envelope at 360 × 360 units until streaming/chunking is designed; do not expand the ground plane just to add content.
- Treat the current procedural scene as a prototype foundation, not a finished environment.

## Next production priorities

1. Replace primitive façades in the Bell Street vertical slice with a consistent reusable period-building kit.
2. Rework the HUD into a compact layout; keep transient activity messages out of the permanent screen stack.
3. Improve camera framing and movement feel, then validate the player and interaction loop in Godot.
4. Build a representative, polished block before applying the kit across the rest of the map.
5. Only after the core block meets the target quality should the map expand again.


## Integrated production pass

The latest implementation now covers all five production tracks in one pass:

1. Shared period façade language: muted masonry variation, stone base and window frames, vertical piers, cornices/parapets, striped shop awnings, enamel street signs and period street furniture.
2. Character presentation: additional shirt/tie/lapel/eye details and velocity-scaled limb motion with a small gait bob.
3. Bell Street: curb edges, a marked crossing, shop approaches, hydrants, bins, planters and improved diner/shop furnishing and lighting.
4. Vehicle and camera: a more complete period sedan silhouette with hood/trunk separation, bumpers, grille, lamps, running boards and mirrors; third-person spring-arm camera and smoother acceleration/deceleration.
5. Quality gate: see [QUALITY_STANDARD.md](QUALITY_STANDARD.md). The next map expansion is blocked until this vertical slice is reviewed against it.

These are procedural blockout-quality improvements, not final production assets. The target low-end PC still needs an in-editor visual/performance pass.
