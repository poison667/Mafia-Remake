# MRemake — Visual and Gameplay Quality Standard

This is the acceptance gate for the Bell Street vertical slice and every future district. A district is not considered complete because it has many buildings or interactions; it must pass these checks.

## 1. Period architecture

- Mid-century American visual language: brick, limestone, painted timber, dark metal, brass, enamel signage and restrained art-deco geometry.
- Street façades need a readable ground floor, upper-floor windows, frames/sills, a cornice or parapet, a legible entrance and consistent facing.
- Storefronts require distinct signage, display glazing, an awning or canopy, and a pedestrian approach.
- Avoid contemporary glass curtain walls, modern road furniture and mixed architectural periods in the same block.
- Reuse shared materials and meshes. Prefer low-cost mesh details over high-resolution textures until performance is measured.

## 2. Characters

- Player and human NPCs must use the same proportion language and compatible ground alignment.
- Minimum readable silhouette: head, neck, torso, two arms, two legs, hands/feet and clothing separation.
- Idle pose must settle cleanly. Walk/run gait must respond to horizontal velocity and stop without residual bob or limb pose.
- Character collision remains separate from the visual mesh.
- No character should require real-time shadows or expensive skeletal rigs to read clearly at this prototype stage.

## 3. Bell Street playable block

- Streets, curbs, sidewalks, crossings and shop approaches must connect without floating or intersecting geometry.
- Every public-facing shop needs an obvious entrance and a usable interaction point.
- The diner, three shops, public square and residential lane form the first quality-controlled vertical slice.
- The HUD must communicate controls and current status without covering the central view.
- Interiors need a recognizable function through furniture, shelving, lighting and signage—not just an empty room shell.

## 4. Vehicles and camera

- Player vehicle needs a coherent body silhouette, glazing, wheels, bumpers, lights and readable front/rear orientation.
- Driving camera must remain behind the vehicle and return control cleanly to the player camera on exit.
- Third-person camera must avoid clipping through solid geometry and keep the player visible during normal movement.
- Movement should accelerate and decelerate predictably; controls and exit behavior must remain consistent.

## 5. Technical and performance gate

- Godot 4.8 Compatibility renderer is the baseline.
- New systems must be source-reviewed and pass the GitHub Actions Godot headless import/parser and main-scene launch checks.
- Test on the target low-end Intel HD machine at 1280×720. Record average frame rate and any visible stalls before increasing crowd or lighting density.
- Avoid per-prop physics, excessive OmniLights, real-time shadow proliferation, and unbounded per-frame loops.
- Save/load, interactions, interiors, pedestrian routines and vehicle enter/exit must be regression-tested after changes.
- A district may expand only after the previous district passes the visual, navigation, interaction and performance checks.

## Current vertical-slice target

Bell Street Main Avenue → diner → grocery/bookshop/tailor → public square/reading room → residential lane. The larger countryside and Northline districts remain in the project, but new geographic expansion is paused until this slice passes the standard.

## Milestone 051 gameplay usability acceptance checks

- Sprint stamina drains only while sprinting in motion and recovers during rest/normal movement.
- Crouch changes collision capsule and camera height together; test doorways and interior portals.
- Camera shoulder swap and zoom preserve SpringArm collision handling.
- Interaction prompt appears only when a talkable target is under the camera ray and in range.
- Pause freezes gameplay while keeping pause-menu controls responsive; resume restores mouse capture.
- Vehicle speed is readable while driving; headlights and horn respond only during driving.
- Clock and coordinate readouts remain compact and do not obscure the central play view.


## Milestone 055 acceptance checks

- Vehicle chase camera shortens when the SpringArm intersects solid geometry and remains behind the vehicle.
- Mouse look changes the camera only; WASD remains responsible for vehicle movement and steering.
- Mouse-wheel zoom remains within the configured chase-distance range.
- Wheels rotate in the correct direction for forward and reverse travel.
- Brake lamps respond only while braking; reverse lamps respond only while moving backward.
- Cabin glazing remains visually distinct from bodywork and the dashboard/seats remain visible from normal exterior camera angles.
- Existing enter/exit handoff returns control to the player's SpringArm camera without leaving the player hidden or collision-disabled.
- Interior finish meshes do not obstruct doorway clearance or interactable targets.


## Milestone 056 acceptance checks

- Bell Street's three retail fronts share a consistent period material and proportion language while retaining distinct shop trim colours.
- Awning valances, supports and signboards remain above the walking clearance and do not obscure the door interaction points.
- Display window frames align with their glass panes and stay attached to the street-facing facade.
- Wall lanterns use emissive meshes rather than adding expensive real-time light sources.
- Planters stay at frontage edges and do not obstruct pedestrian routes.
- Market stall valances and display crates remain inside each stall footprint and preserve the central public walkway.
- Civic square paving joints remain flush with the plaza surface and do not create collision obstacles.

## Milestone 057 acceptance checks

- Kerbs follow the existing road edges continuously and do not intrude into the carriageway or sidewalk walking width.
- Drainage strips and street furniture remain outside the vehicle's main travel line.
- Sidewalk joints are flush visual details and introduce no collision seams.
- Crossing landing pads align with the existing zebra crossing locations and do not block pedestrian approaches.
- Storm drains/manholes remain low-profile and outside the central vehicle path.
- Street-name signs are readable from the sidewalk without intersecting building facades.
- The Northline Street shelter preserves a clear through-route and does not obstruct the stop interaction.
- New lamp heads use emissive materials only; no new real-time light or shadow cost is introduced.
- Parking/loading markings remain inside the existing apron footprint.
- Confirm visual spacing, bus stop clearance, and low-end frame rate in the target PC editor/runtime before calling the vertical slice visually complete.

## Milestone 058 interior acceptance checks

- Shared skirting, picture rails and wall panels must sit flush to the existing room shells without protruding into door openings.
- Ceiling beams and pendants must remain above the player capsule and avoid the camera's normal eye line.
- Framed prints and radiators must remain against the rear wall and not obstruct interaction targets or circulation routes.
- Decorative meshes must remain non-colliding; existing room shell collision is unchanged.
- Emissive fixtures must not create additional realtime light/shadow cost.
- Existing portal positions, shop counters, NPCs and save/interaction IDs must remain unchanged.
- Review each interior in Godot at player height for clipping, material consistency and readability before marking the interior art pass complete.


## Milestone 059 interior-detail acceptance checks

- Grocery produce crates and parcels remain within the side-display footprint and do not obstruct the shop counter or doorway.
- Bookshop shelf stock remains visually attached to existing shelving and does not protrude into the centre aisle.
- Tailor garment rail and hanging forms remain against the rear/side display zone, clear of the proprietor and item counter.
- Diner stools and table service pieces remain outside the portal approach and do not intersect the player route between booths and counter.
- Café pastry case and coffee equipment sit on the existing counter surfaces and leave the menu/calendar interaction points accessible.
- Reading-room shelf stock and table lamps remain on the existing furniture/wall footprint, preserving the book-exchange and catalogue targets.
- Civic-office pigeonhole details remain aligned with the existing sorting unit; public waiting and clerk access remain clear.
- Apartment details remain within each 12 × 10-unit room footprint and do not block the exit portal or central inspection point.
- Portal jambs and threshold strips are visual-only; they must not change portal activation, player clearance or destination transforms.
- Window trim is aligned to the existing glazing and remains non-colliding.
- Confirm each room at player eye height in Godot and recheck low-end performance before accepting the full interior art pass.


## Milestone 060 character-quality acceptance checks

- The facial features, hair and hat remain visually aligned when the head pivot animates.
- Clothing additions must not substantially widen the existing player/NPC collision silhouette.
- Arm and leg cycles should remain phase-opposed and smoothly return to neutral when movement stops.
- Crouched locomotion must remain visibly slower/shorter than upright walking without disabling animation.
- Idle sway and torso lean must remain subtle; no continuous large rotations or exaggerated bobbing.
- Character-ID appearance variants must remain deterministic and use the same shared mesh assembly.
- Pedestrian gait should respond to their low walking speed without producing a full sprint stride.
- Named NPC attention turns must ease toward the player and stop updating when outside the existing attention radius.
- Shoulder camera changes must interpolate without altering spring-arm collision or zoom limits.
- Verify player, named NPC and pedestrian appearance at normal gameplay camera distance and inspect low-end frame pacing.

## Milestone 061 vehicle-quality acceptance checks

- Front/rear orientation is readable through the grille, lamp bezels, trunk and bumper arrangement.
- Chrome trim, fender accents and wheel hubs remain attached to the body/wheel positions and do not intrude into the road surface.
- Dashboard, seat backs and door cards remain visible through the glazing without obscuring the driver view.
- Parked and traffic vehicles use the same period-inspired material/proportion language while remaining visual-only.
- Steering input eases smoothly and speed-sensitive steering remains controllable at low speed and stable at higher speed.
- Camera cornering roll stays subtle; mouse look, spring-arm collision, wheel zoom and player camera handoff continue to function.
- Existing vehicle collision dimensions, traffic route waypoints, save data and world coordinates remain unchanged.
- Confirm visual alignment in Godot and measure frame pacing on the target low-end Intel HD system before accepting the vehicle art pass.

## Milestone 062 architectural acceptance checks

- Ground-floor fascia and limestone stringcourses align with the existing building front and do not cover storefront signage or door interaction points.
- Entrance pilasters and transom details frame the existing door without narrowing the walking approach.
- Upper-floor mullions and bracketed sills remain centred on their corresponding window panes.
- Stepped parapet coping follows the roof footprint and does not float beyond the building silhouette excessively.
- Rooftop service vents remain low-profile and do not imply inaccessible playable interiors.
- Both Bell Street building rows retain their intended facade-facing direction.
- New details remain visual-only, with no collision shapes, realtime lights, changed building footprints or new save fields.
- Inspect the block at street level and from the player chase camera in Godot before approving final art alignment.


## Milestone 063 acceptance checks

- Roof crown variants must remain within the existing building silhouette footprint and must not intersect neighbouring roof details.
- Chimneys, cap courses and paired vents are visual-only and must not create implied access routes or collision ledges.
- Side windows must be attached to the correct left/right elevations and remain aligned when the building is rotated.
- Corner quoins and side stringcourses must not intrude into the street or pedestrian clearance.
- Store display silhouettes must remain behind the existing glazing and not obscure the door approach.
- Rear service bands must remain attached to the rear elevation.
- The pass must affect only the original central block, not rural or industrial building families.
- Confirm visual alignment from street level and the player camera; automated import/parser checks do not replace in-editor visual inspection.

## 6. Evidence required for visual claims

- A screenshot described as in-game evidence must be captured from the running project viewport; generated concept art and mockups are not acceptable substitutes.
- The automated capture must instantiate the configured main scene and use the real player camera.
- The screenshot artifact must exist and the corresponding GitHub Actions job must complete successfully before reporting a verified capture.
- Headless parser/import success is not visual verification. A virtual-display Linux capture is not a substitute for a target-PC test on Windows and Intel HD graphics.
- Visual defects found in the actual capture should guide the next art pass; do not infer visual quality from procedural source code alone.

## Runtime verification follow-up

A successful headless scene launch is not sufficient to prove that the main script can load in the display-backed renderer. The runtime capture stage must also report a created player and camera and produce a non-empty PNG. Duplicate declarations or other script-load errors discovered at runtime must be fixed before visual work continues.

## Dynamic lighting quality gate

- Day/night transitions must follow the authoritative world clock and remain deterministic for a given clock value.
- Night visibility must retain readable streets and player silhouettes; darkness must not become a navigation barrier.
- Lighting must remain compatible with the Godot Compatibility renderer and avoid adding real-time shadow or screen-space post-processing costs.
- Visual acceptance requires inspection of actual runtime captures at morning, midday, dusk, and night; source-level implementation alone is not visual sign-off.

## Main-scene script load gate

The display-backed verification must instantiate the configured main scene and confirm the procedural builder script loads without GDScript parse errors. Expressions derived from untyped nested arrays or loop values must use explicit types/conversions where inference is ambiguous.

Runtime script-load checks must cover every repeated procedural geometry loop. Fixing one occurrence is not sufficient when the same inferred expression appears in a second road segment loop; the full script must load without parse errors.

Display-backed validation must compile dependent scripts as well as the main world builder. Typed values selected from literal arrays should declare their intended Godot type, and every invoked helper must exist on the script that calls it.


## Milestone 070 presentation acceptance checks

- The default status panel must remain compact and leave the central character/building view unobstructed at 1280×720.
- Wallet, stamina, time, position, route and chapter remain visible without opening the detail view.
- F1 reveals and hides schedule, neighbourhood, transit, traffic, signal, railway and retail telemetry without changing gameplay state.
- Interaction prompt, dialogue panel and vehicle status remain aligned to viewport edges when resolution or aspect ratio changes.
- Daylight sky and fog must preserve building/character separation without washing out facade materials.
- The day/night controller remains clock-driven; no new per-frame environment updates, realtime lights or post-processing are permitted.
- Capture the actual main scene after the change and inspect the HUD at both default and F1-expanded states before visual sign-off.


## Milestone 071 visual acceptance checks

- Character tailoring details must remain attached to the shared visual kit and follow existing animation pivots without introducing extra physics.
- Paving joints must sit close to the pavement surface and avoid visible z-fighting at the runtime camera angle.
- Drainage grates and utility covers remain shallow visual meshes with no new collision or navigation obstacles.
- The actual main-scene capture must be checked for street-level readability and for accidental overlap with crosswalks, curbs or interaction prompts.
- Parser/import, headless scene launch and display-backed capture must all pass before M071 is marked visually verified.


## M072 acceptance additions

- Adjacent central buildings must not rely on roof height alone for variation; each receives a deterministic facade identity.
- Upper-storey windows should read as framed sash assemblies, with lintels and mullions rather than plain dark rectangles.
- Facade services (rainwater pipes and service boxes) must sit on the wall plane and remain visually subordinate.
- The default camera's near-side footway must have readable paving scale, joints and entrance thresholds without cluttering the clear walking route.
- Street furniture and bollards must remain outside the primary shop-door approach and must not introduce collision or navigation changes.


## M073 character articulation checks

- Hands must remain attached to the animated arm pivots through walk, sprint, crouch and idle transitions.
- Shoes, soles and trouser creases must follow leg swing without sliding or separating from the lower leg.
- Coat tails may move subtly with gait but must settle smoothly at rest and avoid exaggerated flapping.
- Collar points, tie knot and sideburn details must remain aligned with the head/torso at normal gameplay camera distance.
- Existing actor collision capsules, movement speeds, NPC schedules, camera behaviour and save data must remain unchanged.
- The shared visual must remain lightweight and compatible with the Compatibility renderer; verify with the actual display-backed capture.

### M074 architectural depth checks
- Central buildings should not share identical roof equipment or shopfront silhouettes.
- New rooftop and frontage details must remain visual-only, low-poly, and deterministic.
- Canopies and blade signs must not obstruct entrances or the pedestrian route.
- No new per-detail physics bodies, dynamic lights, textures, or external assets.

### M075 facade-depth checks
- Central block buildings must read as distinct masonry properties rather than one continuous wall colour.
- Window glazing should sit within a visibly layered reveal with coherent jambs, sills and lintels.
- Entrance surrounds and shop fascia details must not obscure doorways or storefront glazing.
- Emissive lantern housings are decorative only; do not add per-window real-time lights.
- Keep the facade pass deterministic, low-poly and free of additional collision bodies.

## M076 acceptance checks
- Tree pits and crowns remain at the outer sidewalk edges and do not block the central walking line.
- The post box, telephone kiosk, clock, hydrant, and notice case remain readable from normal third-person camera distance.
- Transparent kiosk panels use the existing low-cost visual glass helper; no new realtime lighting is introduced.
- Direction plates remain outside crossing landings and existing shop entrance approaches.
- All new props are visual-only; collision, navigation, mission IDs, portals, and road geometry remain unchanged.
- Godot 4.8 import/parser, headless scene launch, and display-backed runtime capture must pass before acceptance.

## M077 acceptance checks
- Grocery, bookshop, and tailor windows must be visually distinguishable from the normal third-person camera.
- Window merchandise must remain behind the glazing and not protrude into the public footway.
- Existing storefront lettering, awnings, lanterns, browse prompts, and interior transitions must remain intact.
- Props remain low-poly and use no additional real-time lights or collision bodies.
- Godot 4.8 parser, headless main-scene launch, and display-backed capture must pass before visual acceptance.


## M078 roofline acceptance

- Bell Street shop roofs should read as finished mid-century commercial buildings, not flat unarticulated boxes.
- Shared coping and cornice details should align across the block; parapet silhouettes should vary by business.
- Chimneys, vents, hatch details, and finials remain low-poly and visual-only.
- New roof geometry must not change doorway clearance, collision, interaction positions, or pedestrian circulation.


## M079 upper-window acceptance

- Upper-storey windows should read as individually framed sash openings, not flat dark rectangles.
- Stone framing, shadow depth, brass joinery, sills, and keystones must remain aligned with the existing window grid.
- Iron guards are selective accents, not a repeated continuous barrier.
- Ground-floor retail displays and door clearance must remain unobstructed.
- Added detail remains visual-only and low-cost for the Compatibility renderer.

## M080 side-elevation acceptance checks

- Corner piers, alternating quoins and horizontal stringcourses must meet cleanly at the front and rear wall junctions.
- Side sash windows must remain on the side wall plane, with visible recess, frame, meeting rail, sill and brackets; they must not intersect the building collision shell.
- Parapet coping must return along both side elevations without extending beyond the building footprint excessively.
- Rear rainwater stacks and service-door variants must remain attached to the correct side plane for both building-row orientations.
- Corner lantern plaques and vertical facade joints must remain visually subordinate and must not resemble new interaction targets.
- The pass remains central-city only, deterministic, low-poly and visual-only; no new collision bodies, navigation obstacles, lights, save fields or interaction IDs.
- Confirm both building-row orientations in the display-backed runtime capture; headless parser success alone is not visual sign-off.

## M081 masonry-transition acceptance checks

- Adjacent property boundaries must read as narrow joints, not wide gaps or duplicated wall strips.
- Returned plinth blocks and capstones must sit at the two front corners and remain clear of door openings.
- Cornice and belt-course end treatments must terminate cleanly without protruding into neighbouring building footprints.
- Threshold stones must remain below the doorway and not create collision or trip geometry.
- Address tablets and service grilles are selective visual details and must not be interpreted as new interaction targets.
- Parapet seam caps must remain within the existing roof silhouette.
- The pass is central-city only, deterministic, low-poly and non-colliding; no navigation, interaction IDs, save fields or building dimensions change.
- Verify the result in both rotated and unrotated Bell Street rows using the display-backed main-scene capture.


## M082 entrance-detail acceptance checks

- The new limestone jambs and lintel must frame the existing central entrance without covering the adjacent display windows.
- Transom glazing and brass muntins must sit above the door leaf and remain visually separate from the main shop sign.
- Door pull and kick plate must remain shallow decorative meshes and must not change collision or doorway clearance.
- Number and opening-hours plaques must remain legible at normal third-person street distance and must not be confused with interaction prompts.
- Trade crests must use the matching grocery, bookshop and tailor accent colours.
- The caption rail must remain below the window merchandise and not obscure the shop's browse target.
- The pass must remain deterministic, low-poly and visual-only; no new collision, lights, portal transforms, interaction IDs or save fields.
- Validate with Godot 4.8 import/parser, headless main-scene launch and an actual display-backed runtime capture.


## M083 timber-door acceptance checks

- Each door leaf must sit inside the M082 jambs without covering the transom or neighbouring display windows.
- The glazed upper lite must remain visibly distinct from the stained-oak framing.
- Lower panel mouldings must remain within the door slab and not protrude into the pedestrian approach.
- Brass push plates, escutcheons and hinges must align to the same leaf on all three shops.
- Threshold strips must remain shallow and must not alter the existing doorway collision or portal.
- Trade lettering must be decorative only and must not be mistaken for an interaction prompt.
- The pass must remain deterministic, low-poly and visual-only, with no new collision, lights, save fields or interaction IDs.
- Validate through Godot 4.8 import/parser, headless main-scene launch and display-backed runtime capture.


## M084 retail display acceptance checks

- Display plinths, sill beads, stone returns, and brass pane rails must remain aligned with the three existing shop window bays.
- Grocery produce details must remain within the grocery glazing and not spill into the entrance or public footway.
- Bookshop display props and title cards must remain behind the display plane and preserve the readable book merchandise.
- Tailor garment accents and plinth must remain within the tailor window footprint and not intersect the doorway.
- Brass display housings and rosettes are decorative; they must not add real-time lights or new interaction prompts.
- No new collision bodies, portal transforms, shop target IDs, navigation routes, or save fields are permitted.
- Godot 4.8 import/parser, headless main-scene launch, and display-backed screenshot capture must pass; inspect the actual screenshot before making visual-quality claims.


## M085 shop-approach acceptance checks

- The forecourt must stay within the existing shop-side pedestrian zone and must not extend into the carriageway.
- Each stone landing and brass nosing must align with its existing entrance centre.
- A-frame boards must remain offset from the doorway interaction axes and leave a clear approach to each entrance.
- Newspaper rack, umbrella stand, and bollards must remain at the outer edges of the retail frontage.
- The existing bus shelter and its passenger waiting area must remain unobstructed.
- No new collision bodies, interaction targets, portal transforms, navigation routes, or save fields are permitted.
- Godot 4.8 import/parser, headless main-scene launch, and display-backed runtime capture must pass before visual verification is claimed.


## M086 civic-square acceptance checks

- The fountain remains within the existing 28 × 20-unit public-square footprint and leaves the reading-room approach and existing bench/planter zones clear.
- The octagonal basin, cap course, recessed bowl, water insert, brass rim, pedestal and finial remain concentric and visually layered.
- The eight radial inlays remain shallow and sit close to the existing paving surface without visible z-fighting.
- The dedication tablet faces the reading-room approach and does not resemble an interaction prompt.
- The fountain remains visual-only: no collision bodies, particles, realtime lights, interaction IDs, portal transforms, navigation changes or save fields.
- Godot 4.8 import/parser, headless main-scene launch and display-backed runtime capture must pass; inspect the actual screenshot before making visual-quality claims.


## M087 Bell Square acceptance checks

- The octagonal apron remains flush with the square and does not cover the fountain basin or its existing radial inlays.
- Pale outer and brass inner rings remain concentric with the fountain.
- Four approach stones remain aligned to the cardinal axes; paired seats, drain grilles and lantern plinths remain inside the square footprint and outside the reading-room doorway approach.
- New props remain visual-only, with no collision bodies, interaction IDs, navigation routes, portal changes or save fields.
- The CI camera override is confined to `scripts/ci_capture.gd` and does not write to player settings or persistent state.
- The runtime artifact must show the actual Godot scene with the fountain visible; inspect the image before claiming visual success.


M087 follow-up gate: `_add_streetscape_box` must receive `Color` arguments, while `MeshInstance3D.material_override` retains `Material` resources. Seat coordinate arithmetic is explicitly typed. Radial inlays must sit above the apron top surface rather than being occluded. Do not mark M087 visually accepted until the corrected revision's Godot parser, headless launch and runtime screenshot all pass.


## M088 civic furniture quality gate
- Use restrained period materials: dark iron, deep green enamel, oak, brass, and aged paper.
- Keep public-information text readable at close range without adding expensive lighting or transparent glass layers.
- Preserve existing square interactions and all pedestrian clearance; props remain non-colliding.


## M089 streetscape quality gate
- Public furniture must remain subordinate to the fountain and preserve clear pedestrian approaches.
- Use low-profile stone, iron, enamel, and brass details with restrained geometry counts.
- No new dynamic lights, physics bodies, or per-frame updates for static furniture.


## M090 architectural quality gate
- Exposed side elevations must receive the same deliberate base, opening, horizontal-course, and roof-termination treatment as the principal frontage.
- Window rhythm must be regular and restrained; use recessed glazing and narrow brass details rather than oversized decorative panels.
- Drainage elements should terminate at a visible stone shoe and use sparse wall brackets.
- Side-elevation additions remain non-colliding and must not obstruct the square's existing routes.


## M091 reading-room entrance quality gate
- Entrance piers and lintel must frame the existing portal without narrowing its activation or player-clearance area.
- Door leaves, glazing, lower panels and brass hardware must remain visually aligned and subordinate to the reading-room sign.
- Threshold and approach steps must connect to the square without creating collision or navigation obstacles.
- Lantern fittings must use static/emissive presentation geometry only; do not add real-time light sources.
- Preserve the existing portal destination, interaction IDs, square circulation and low-end Compatibility-renderer budget.


## M092 reading-room ground-floor facade gate
- Continuous plinth and stringcourse must read as one aligned masonry system across the frontage.
- Window jambs, lintels, sills, and support brackets must frame the existing glazing without obscuring the usable glass area.
- Mullions and transoms remain thin static trim; no real-time lights or expensive material effects.
- End pilasters must align with the building corners and remain clear of the M091 entrance piers and portal.
- Preserve pedestrian circulation and low-end Compatibility-renderer performance.

## M093 — Civic upper-facade quality gate
- Upper openings must share a consistent module, reveal depth, sill height and lintel alignment.
- Stone surrounds must remain visually distinct from recessed glazing; brass and iron divisions must be restrained and legible.
- Pilasters, wall panels and cornice must align with the existing ground-floor stringcourse and building width.
- Roofline additions must remain within the reading-room footprint and must not obstruct the entrance, square circulation or existing side-elevation details.
- All M093 pieces remain static and non-colliding to preserve low-end Compatibility-renderer performance.

## M094 — Roof and corner continuity gate
- Front and east roof edges must meet without a visible break at the building corner.
- Coping and cornice profiles must remain consistent in material and projection across the turn.
- Roof fixtures must remain low-profile and within the building footprint; avoid blocking the existing parapet and ventilators.
- Rainwater hopper and shoe must align with the east downpipe.
- All roof additions remain static and non-colliding for Compatibility-renderer performance.

## M095 — Facade material readability gate
- Glazing must sit visibly behind stone reveals and retain a distinct material response.
- Reflections are restrained static accents, not bright emissive panels or fake light sources.
- Stone, shadow joints, glass and brass must remain visually distinguishable at the default camera distance.
- Added details must not cover existing mullions, signs, door hardware or usable entrances.
- Prefer simple box meshes and shared local materials; do not add collision or dynamic lights for decorative trim.


### M096 — Entrance-detail quality gate
- Door hardware, glazing divisions and mouldings must remain visually aligned with the two existing door leaves.
- Entrance detailing must not cover the portal trigger, change its destination, obstruct the approach or introduce collision.
- Use static box meshes and shared low-cost materials; avoid additional real-time lights and high-poly assets.


### M097 — Side-elevation quality gate
- Keep side-window reveals, lintels and sill supports aligned with the existing three window openings.
- Preserve the rainwater pipe position and ensure decorative clips do not obscure it.
- Maintain a continuous plinth datum and readable corner transitions without blocking pedestrian circulation.
- Keep additions static, low-poly and non-colliding.


## M098 rear-elevation quality gate
- Rear plinth, belt course and cornice must align with the established side-elevation datums.
- Three rear sash bays must retain consistent reveals, glazing, lintels, sills and brass divisions.
- The service door must remain clear of the east-corner downpipe and must not create a new portal or interaction target.
- Rear quoins and cornice returns must stay within the existing 18 × 12-unit building envelope.
- All additions remain static, low-poly and non-colliding; preserve the Compatibility-renderer budget and existing navigation.


## M099 rear-court quality gate
- Rear-court setts must align with the existing square paving grid and remain below the building's decorative plinth datum.
- Edge kerbs must define the court without narrowing the clear pedestrian route.
- The service-door landing and shallow risers remain visual-only and must not alter the existing doorway trigger or movement collision.
- Drainage channel, grate accents and splash pad must align with the east rear corner and avoid z-fighting.
- The enamel service plaque faces the court and remains decorative, with no new interaction ID.
- Preserve the Compatibility-renderer budget; require Godot import/parser, headless launch and display-backed capture before visual acceptance.


## M100 — Reading-room corner integration acceptance
- All four building corners must read as deliberate intersections of adjacent elevations, not isolated facade planes.
- Horizontal plinth, shadow-joint, cornice and roof-coping datums must align across adjoining walls.
- Roof curb and coping runs must close at the corners with consistent thickness and restrained materials.
- Decorative additions remain low-poly, static and non-colliding; no portal, footprint or navigation regression is permitted.


## M101 — Civic forecourt acceptance
- The entrance approach must read as a continuous pedestrian route from the square to the doorway.
- Paving hierarchy uses a central lighter axis, restrained border strips and consistent large-format joints.
- Drainage and metal inlays remain flush enough to avoid creating traversal obstacles.
- Decorative geometry must not obstruct the fountain, existing benches, entrance portal or navigation.


## M102 — Public-realm finishing acceptance
- Street furniture must appear grounded by coordinated plinths or paving pads rather than floating above the square.
- Planter caps and metal accents use restrained period materials and consistent dimensions.
- Entry markers define the edge without blocking pedestrian movement.
- Drainage channels remain flush, visually legible and outside primary walking routes.


## M103 — Street-corner transition acceptance
- Corner treatments must clarify the edge between civic paving and street without creating collision obstacles.
- Stone caps, sett joints and drainage details must share the square's established material palette.
- Drain mouths must sit beside clear pedestrian openings, never across the primary walking line.
- Survey markers remain flush and visually restrained.


## M104 — Side-street frontage acceptance
- Kerbs must remain low and segmented so lateral approaches stay visually and physically open.
- Coping and shadow joints should match the reading-room forecourt's stone palette.
- Drainage channels must sit inside the kerb line and avoid the main walking axis.
- Datum plates and landing details remain flush or shallow, with no new collision obstacles.


## M105 — Building-to-street transition acceptance
- Front, side and rear apron panels must meet the reading-room facade without covering door openings or existing plinth details.
- Pale perimeter bands and dark joints must align cleanly at all four corners without z-fighting.
- Paving joints remain shallow and non-colliding; no new raised barriers or route restrictions are permitted.
- Brass threshold details must remain outside the portal activation volume and preserve the clear entrance approach.
- Validate with Godot 4.8 import/parser, headless main-scene launch and display-backed runtime capture before visual acceptance.


## M106 — Facade base and glazing acceptance
- Plinth shadow and cap courses must remain visually separated and avoid z-fighting with existing facade geometry.
- Masonry joints must be restrained, aligned to the display bays and must not read as structural cracks.
- Glazing reveals and highlights must remain subtle, with no opaque overlays obscuring the original window glass.
- Sill rails and brass pins must align symmetrically across both display windows.
- All additions remain non-colliding and must preserve the entrance portal and public circulation.
- Validate through Godot 4.8 script parsing, headless scene launch and actual viewport capture.


## Campaign progression acceptance
- Every authored chapter objective target must resolve to an existing world interaction ID.
- Objective progression must advance only when the current target is interacted with; unrelated interactions must not skip steps.
- Campaign progress must report completed chapters and completed objectives accurately, including the fully completed state.
- Version-one saves completing the original three chapters must migrate to Chapter IV in the expanded campaign.
- Invalid chapter indices must be clamped before indexing the chapter array.
- Verify all eight chapters, 32 objectives, save/load migration and HUD updates in Godot 4.8 runtime testing.


## Save integrity acceptance
- A failed temporary write must not replace the current primary save.
- A successful subsequent save must preserve the previous primary as the recovery backup.
- Version-two payloads must fail validation if any checksummed field changes.
- Loading must validate all sections before mutating player or manager state.
- A damaged primary must recover from the backup without overwriting that valid backup.
- Version-one saves without checksums must remain loadable for migration.
- Run `tests/save_manager_test.gd` with Godot 4.8 in headless mode on every CI push.


## Autosave acceptance
- Autosaves run only while gameplay is active and pause while the game is paused.
- Autosaves use the same checksum, staged-write and backup-recovery path as manual saves.
- Mission completion, chapter completion and pause-menu exit trigger checkpoints.
- Autosaves must not interrupt play with modal dialogue or steal player input.
- Failed autosaves must preserve the previous valid primary or backup save.


## Field journal acceptance
- The journal must report current campaign chapter and objective progress without altering progression state.
- Mission, errand, social favor, freight, depot, rural delivery and retail stock summaries must reflect manager state.
- Exploration summary must report discovered regions and the current waypoint when selected.
- Journal refreshes after world interactions, story changes, relationship changes and save loading.
- Journal content must remain scrollable on the 1280×720 validation viewport.
- Run `tests/field_journal_test.gd` with Godot 4.8 headless on every CI push.


## Community profile acceptance
- Reputation points are awarded only for explicitly completed activities, never for repeated inspection or ordinary conversation.
- Each activity event ID can award points at most once, including after save/load.
- Rank is derived from the stored point total and must remain consistent after loading.
- Rank advancement emits one notification per newly crossed rank.
- The Field Journal reports rank, points, next-rank distance and unique activity count.
- Save schema version 3 stores profile points and the unique event ledger; legacy version 1 and 2 saves remain loadable.
- Run `tests/community_profile_test.gd` with Godot 4.8 headless on every CI push.
