# MRemake — Original Open-World Narrative Prototype

A clean-start Godot 4 project for an original mid-century open-world narrative game. It uses original characters, locations, writing, and systems.

## Current status

**Campaign expansion — The Town Chronicle.** The narrative now spans eight chapters and 32 objectives across Bell Street, Westfield and the Northline countryside, with campaign progress tracking and legacy-save migration. The reading room's plinth, display-window reveals, spandrels, sill hardware and side-base details now share a clearer material hierarchy. The reading room now has coordinated front, side and rear paving aprons, perimeter stone bands, expansion joints, corner transitions and a brass entrance threshold detail. The public reading room now has a defined limestone entrance surround, paired oak door leaves, glazed upper panels, brass hardware, a dressed threshold and shallow approach steps, paired lantern fittings, and an enamel civic plaque. The M090 east elevation and M091 principal frontage now form a coordinated exterior treatment. The project remains a lightweight procedural Godot 4 prototype using the Compatibility renderer. GitHub Actions validates imports, script parsing, main-scene launch, and captures the actual player-camera runtime.

Earlier milestones established the Bell Street commercial and residential districts, public square and civic services, market, bus route, ambient traffic and signals, parking, and Northline Service. The project remains a lightweight, procedural Godot 4 prototype using the Compatibility renderer.

A Godot 4.8 headless validation workflow has been added to GitHub Actions. Its first run has not yet been observed; local editor testing remains the final check for the current visual changes.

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
- E — interact; enter/exit the car, diner, shops, homes, and public reading room
- J — toggle mission journal
- I — toggle inventory
- R — neighborhood relationships and Walter’s garden-care favor
- E — enter/exit Miller House, Parker Apartments, and Holloway Flats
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
- [x] 007 — pedestrian routines and district activity
- [x] 008 — district expansion and richer world interactions
- [x] 009 — enterable shops, purchases, and persistent inventory
- [x] 010 — wallet/inventory HUD, shopkeepers, and saved neighborhood errands
- [x] 011 — residential lane, three enterable homes, and furnished interiors
- [x] 012 — named residential characters, caretaker, and shared community garden
- [x] 013 — lightweight resident schedules and neighborhood activity status
- [x] 014 — resident relationships, one-time social favor, and persistent social progress
- [x] 015 — personal resident favors, shared memories, and relationship-aware dialogue
- [x] 016 — ambient neighborhood events, resident social moments, and storefront activity
- [x] 017 — public square, enterable reading room, and community book exchange
- [x] 018 — Corner Cup café, furnished public interior, civilian characters, and town calendar
- [x] 019 — civic office, mail services, and town routines
- [x] 020 — Bell Street Market and additional pedestrian loops
- [x] 021 — Bell Street Loop public transit
- [x] 022 — civilian traffic circulation
- [x] 023 — traffic signals and pedestrian crossings
- [x] 024 — parking bays, parked civilian cars, and roadside details
- [x] 025 — Northline Service station, forecourt pumps, and enterable workshop office
- [x] 026 — Northline rural road, countryside hamlet, local residents, and enterable farmhouse
- [x] 027 — extended farm track, crop fields, orchard, packing shed, and rural characters
- [x] 028 — produce collection yard and rural resident routines
- [x] 029 — Willow Run riverside route and bridge
- [x] 030 — Willow Lake settlement, dock, boat, and lakeside exploration

## Validation

Source references and GitHub read-back are checked after milestone commits. A successful commit does not imply the project has launched in Godot; runtime status is reported separately.

See [CHANGELOG.md](CHANGELOG.md) and [DEVELOPMENT_STATUS.md](DEVELOPMENT_STATUS.md).


## Milestone 018 — Town café and public life

The Corner Cup café now connects to the east side of the public square. It has an enterable, furnished interior with a counter, display, tables, seating, menu, and community calendar. Clara Bennett, Samuel Price, and café proprietor Miriam Cole add new conversations to the public district. All additions use existing interaction and portal systems with lightweight procedural geometry.


## Milestone 019 — Civic office and town routines

Added the Bell Street Post & Civic Office beside the public square, with an enterable interior, public service counter, mail shelves, waiting area, service information board, and exterior post box. Evelyn Ward staffs the office, while courier Thomas Gray and news vendor Ada Finch add civilian conversations and lightweight daily movement between public locations.


## Milestone 020 — Bell Street Market

Expanded the commercial district with an open-air market square, three covered stalls (produce, flowers and garden supplies, and household goods), a public market noticeboard, and two additional pedestrian walking loops. George Bell, Lydia Hart, and Frank Doyle staff the stalls, while Nora Ellis and Peter Shaw add foot traffic around the market. The market uses lightweight procedural geometry and existing dialogue/interactable systems.


## Milestone 021 — Bell Street Loop transit

Added four marked bus stops serving Main Avenue, Market Square, Northline Street, and the West Connector. A low-poly town bus now follows a continuous route through the existing street network, pauses at each stop, and reports its current stop/departure state in the HUD. Each stop has an E-key route-information interaction. The bus is deliberately non-colliding and uses a lightweight Node3D route controller so it cannot obstruct the player or add vehicle physics overhead.


## Milestone 022 — Town traffic

Added four low-poly civilian cars in distinct paint colors, following a continuous loop along the existing main avenue, north-south connectors, and Bell Street. Vehicles turn at route corners and circulate independently of the bus. A compact HUD line reports the ambient traffic state. Traffic cars are visual-only Node3D actors with no collision or physics simulation, keeping the system inexpensive on low-end hardware.


## Milestone 023 — Junctions and pedestrian crossings

Added synchronized three-color traffic signals at key street junctions, with timed green, amber, and red phases. Civilian traffic pauses at controlled route points during red and amber phases, then resumes on green. Added zebra-style pedestrian crossings across the main avenue, secondary street, and both connectors, plus a dedicated HUD signal-state indicator.


## Milestone 024 — Parking and roadside life

Added three compact off-street parking bays serving the civic, market, and residential areas, with painted stall dividers, parking signs, and five parked civilian cars including a marked taxi. Added street bins, a newspaper box, planters, and a short bollard row to give public spaces more street-level detail. Parked vehicles are decorative, non-colliding models and do not run physics or per-frame scripts.


## Milestone 025 — Northline Service

Added a roadside service station on the west approach to town, connected to an extended section of Main Avenue. The forecourt includes a canopy, two visual fuel pumps, a service-hours board, and a separate workshop frontage. The enterable service office has a counter, service records, and mechanic Leon Mercer. All new geometry is procedural and uses the existing interaction and interior-portal systems.


## Milestone 026 — Northline countryside settlement

Added a rural spur from the west approach of Main Avenue, leading to a compact settlement beyond the service station. The hamlet includes a farmhouse, general store, barn, old stone well, cultivated plot, roadside trees, and timber fencing. Mabel Carter and Elias Ford add local conversations. The farmhouse has a furnished enterable interior with an inspection interaction and return portal. New content uses existing procedural geometry, NPC, interaction, and portal systems.


## Milestone 027 — Northline farmland and orchard

Extended the world footprint and continued the countryside eastward with a farm track connecting the hamlet to two cultivated field plots, visible crop rows, a small orchard, and a packing shed. Added farm-track signage and inspection interactions for the fields, orchard, and shed. Graham Pike and Iris Bell add local conversations. The new area uses simple surfaces and the existing rural-prop and interaction helpers.


## Milestone 029 — Willow Run riverside route

Added Willow Run, a narrow countryside waterway running beside the eastern fields, with a raised timber-and-stone bridge carrying the existing farm track across it. A riverside footpath, Willow Bend rest stop, bridge inspection, waterway information, and route marker create a connected scenic destination without adding physics-heavy systems.


## Milestone 031 — Northline woodland trail

A woodland lane now branches west from Northline Hamlet and winds through a compact forest to a ranger cabin and a small clearing. Trail markers, benches, trees, and two residents with lightweight routines create another walkable countryside destination. The implementation reuses existing procedural geometry, interaction, NPC, and schedule systems.


## Milestone 032 — Ridgeview Lodge and mountain road

A winding gravel road climbs from the western countryside to Ridgeview Lodge on a small hilltop plateau. The route adds hillside trees, roadside markers, a veranda, visitor notice, and a lookout over the Northline valley. Eleanor Finch and Daniel Cross add local dialogue and lightweight lodge/overlook routines. Existing procedural geometry and interaction systems are reused.


## Milestone 033 — Bell Street East railway

Added a low-poly railway loop along the northern edge of the eastern town district, with a passenger platform, covered waiting area, small station building, pedestrian access path, and timetable information point. A lightweight visual-only passenger train circulates continuously and pauses at Bell Street East for boarding. Harold Bennett and Lily Morgan add station dialogue and simple daily routines. The railway uses a dedicated controller script and does not add physics-heavy vehicle simulation.


## Milestone 034 — Northline Fields station and freight yard

Extended the eastern railway corridor into the Northline farm district. Northline Fields adds a rural passenger platform, covered waiting area, station access path, and timetable interactions. A separate freight yard includes a goods shed, loading apron, stacked supplies, and a stationary freight wagon. Ruth Calder and Owen Price add station and yard dialogue with lightweight routines. The new rail-side infrastructure reuses the existing procedural railway and resident systems.


## Milestone 035 — Northline railway operations

- Extended the rural railway to the farm-track crossing and completed a passenger route that calls at both Bell Street East and Northline Fields.
- Added a short reinforced drainage bridge beneath the countryside track.
- Built a rural signal cabin, fixed branch signal heads, and contextual railway inspection points.
- Added a marked farm-road level crossing with warning posts and striped visual barrier arms.
- Kept railway props lightweight and visual-only; no new physics, animation timers, or dependencies.
- Godot parser/runtime validation remains pending.


## Milestone 036 — Northline freight operations

- Added a covered freight loading dock with three clearly marked produce pallet bays, a handling trolley, and a loading manifest.
- Added an interactive dispatch-check sequence: read the manifest, inspect the produce pallets, inspect the waiting wagon, and report the completed check to Owen Price.
- Completing the one-time freight check awards $20 through the existing wallet system.
- Freight job progress is included in F5/F9 save data; older saves default to an available freight check.
- Reused the existing world interaction and mission cash systems; no physics-heavy freight simulation or new external dependencies.
- Godot parser/runtime validation remains pending.


## Milestone 037 — Northline goods depot and countryside logistics

- Added a dedicated Northline Goods Depot, separate from the railway goods shed, with a covered receiving apron, marked storage bays, stock stacks, and depot signage.
- Connected the depot to the farm track and Northline Fields station approach with a short service-road network.
- Added a visual-only local delivery truck, receiving/dispatch inspection points, and a service-road route marker.
- Added depot clerk Martha Cole and delivery driver Henry Vale with lightweight daily routines.
- Added a one-time stock-audit activity: review the manifest, inspect storage, check the dispatch bay, and report to Martha for a $15 reward.
- Extended freight save data with backward-compatible depot-audit progress.
- Reused existing procedural geometry, NPC, schedule, interaction, and cash systems; Godot parser/runtime validation remains pending.


## Milestone 038 — Northline rural delivery loop

- Added a signed countryside delivery route connecting the goods depot, farm produce collection yard, Northline Hamlet, and the existing farm track.
- Added a marked produce-yard turnout and a dedicated hamlet delivery stop.
- Added Beatrice Lane at the produce collection point and Arthur Webb at the hamlet store, with lightweight daily routines.
- Added a persistent delivery activity: dispatch the route, confirm the produce stop, confirm the hamlet stop, and report back to Henry Vale for a one-time $18 reward.
- Extended freight save data with backward-compatible route progress; existing saves begin with the new route available.
- Reused existing road, sign, NPC, interaction, schedule, and wallet systems; Godot parser/runtime validation remains pending.


## Milestone 039 — Northline countryside visitor centre

- Added a signed access spur, visitor parking, and an accessible approach from the farm track.
- Built an enterable countryside visitor centre with reception, seating, regional wall map, and destination brochures.
- Added a regional route map covering Northline Hamlet, Willow Run, Willow Lake, the woodland trail, Ridgeview Lodge, farm destinations, and passenger rail connections.
- Added a public picnic shelter, visitor facilities block, drinking fountain, and bicycle racks.
- Added visitor coordinator Grace Holloway and traveller Peter Lang with lightweight daily routines.
- Reused existing procedural geometry, portal, interaction, NPC, and resident-schedule systems; Godot parser/runtime validation remains pending.


## Milestone 040 — Willow Lake recreation and nature loop

- Added a marked west-bank walking path that connects the existing Willow Lake shore routes.
- Added a birdwatching shelter, shoreline nature guide, trail markers, benches, and lighting.
- Added a north-shore recreation green with picnic seating and a loop information point.
- Added Olivia Marsh and George Ellis with lightweight schedule-driven routines.
- Reused existing procedural geometry, world interactions, NPCs, and resident schedules; Godot parser/runtime validation remains pending.


## Milestone 041 — Ridgeview Meadow Wildlife Reserve

- Added a signed walking spur from the mountain road to a protected meadow and pond habitat.
- Built a short nature loop linking a raised observation deck, screened wildlife hide, habitat guide, and community survey board.
- Added low-cost static bird models, meadow planting, woodland-edge trees, trail markers, and resting points.
- Added wildlife volunteer Elise Porter and naturalist Ben Carter with lightweight daily routines.
- Wildlife activities focus on observation, nature walks, and non-intrusive community sightings; Godot parser/runtime validation remains pending.


## Milestone 042 — Pine Hollow Campground

- Added a signed access road branching from the Ridgeview Lodge approach to a new countryside campground.
- Added reception, two rental cabins, three marked tent pitches, a communal picnic shelter, wash block, shared fire circle, benches, and site signage.
- Added a signed pedestrian link back toward Ridgeview Lodge and the wildlife reserve.
- Added campground caretaker Mara Ellis and visitor Simon Reed with lightweight schedule-driven routines.
- Reused existing procedural geometry, interaction, NPC, and resident-schedule systems; Godot parser/runtime validation remains pending.


## World architecture

See [docs/WORLD_ARCHITECTURE.md](docs/WORLD_ARCHITECTURE.md) for the current map dimensions, coordinate conventions, district plan, and runtime architecture.


## Milestone 043 — Northline Countryside Road Network

- Added a signed 4.8-unit-wide rural connector between Pine Hollow Campground and the southern entrance to Ridgeview Meadow Wildlife Reserve.
- Confirmed the wider route graph through the existing mountain road: Northline Hamlet → lower mountain junction → Ridgeview Lodge → Pine Hollow, with the reserve reached by the new connector and existing reserve approach.
- Added five wooden directional markers, four route-information interactions, reflective bend posts, two low-cost lamps, and roadside trees.
- Reused existing flat-surface, prop, interaction, and rural landscaping helpers; no new dependencies or physics-heavy road simulation.
- Godot parser/runtime validation remains pending.

## Milestone 044 — Westfield countryside homesteads

- Added a 4.8-unit residential lane branching from the lower mountain-road approach, with three short property driveways.
- Added Ashcroft Farm, Meadowgate House, and Brookside Farm, each with a distinct farmhouse palette, separate barn/outbuilding, vegetable garden, mailbox, property sign, and inspection points.
- Added Clara Ashcroft, Thomas Meadow, and Ruth Brook with lightweight home/garden/lane routines.
- Reused the existing procedural building, surface, fence, tree, interaction, NPC, and resident-schedule systems.
- Kept the current 280 × 280 world footprint; Godot parser/runtime validation remains pending.

## Milestone 045 — Westfield community and rural services

- Added Westfield School with an enterable classroom, classroom desks, reading noticeboard, and school term information.
- Added Westfield Community Hall with an enterable meeting room, public meeting register, and gathering space.
- Added a covered rural post point with household mail sorting, parcel shelf, and collection information.
- Added a public community green, benches, trees, events notice case, and a pedestrian spine connecting Westfield Lane to the new services.
- Added Ellis Cottage and Finch Cottage with gardens, mailboxes, property signs, and two new household residents.
- Added Edith Palmer, Robert Hayes, and Nell Carter with lightweight daily routines.
- Reused the existing procedural geometry, interaction, portal, NPC, and resident-schedule systems. The world remains 280 × 280; Godot parser/runtime validation remains pending.

## Milestone 046 — Northline Rural Link

- Added a continuous rural shuttle route connecting Bell Street West, Northline Hamlet, Lower Mountain Junction, and three Westfield stops.
- The route follows existing road geometry: the west end of Main Avenue, the Northline hamlet spur, the winding lower mountain road, the Westfield access spur, and Westfield Lane.
- Added six covered bus stops with route information interactions and a regional route board.
- Added a short marked pedestrian connection between the Northline Hamlet stop and the settlement lane.
- Extended the existing lightweight bus controller with a configurable destination display name so the town loop and rural shuttle can share one script.
- Kept the 280 × 280 world footprint and Compatibility-renderer-friendly visual-only vehicle approach. Godot parser/runtime validation remains pending.



## Milestone 047 — Northline town expansion

- Expanded Northline from the original hamlet into a connected small-town centre south of the settlement lane.
- Added an 8-unit-wide commercial street and connected it to the hamlet road, existing farm track, and countryside visitor-centre access.
- Built Northline Town Square with benches, lighting, a public notice case, and a regional transport board.
- Added three enterable businesses: Northline Bakery, Northline Café, and Northline Hardware, each with an interior counter and one purchasable local item.
- Added an enterable Northline Town Hall, public meeting register, public convenience block, and drinking fountain.
- Added five town residents with lightweight daily routines and two pedestrian loops.
- Extended the Northline Rural Link through the new town centre and added a town-square stop.
- Kept the world at 280 × 280 units with no new external dependencies. Godot parser/runtime validation remains pending.


## Milestone 048 — Northline residential quarter

- Added a residential street and farm-track access spur on the eastern side of Northline.
- Built four enterable homes—Oakfield House, Maple Row House, Cedar Cottage, and Linden House—with separate furnished interiors, mailbox/entrance portals, kitchen gardens, fences, and trees.
- Added a shared residential green, neighbourhood noticeboard, and shared mail kiosk.
- Added four named residents with lightweight daily routines and two pedestrian loops.
- Connected the residential quarter to Northline Town Square by a marked pedestrian route.
- Kept the 280 × 280 world footprint and reused the existing residential-house, portal, NPC, schedule, and pedestrian systems. Godot parser/runtime validation remains pending.


## Milestone 049 — Northline commercial and industrial district

- Expanded the shared ground plane from 280 × 280 to 360 × 360 units (X/Z bounds -180 to +180) to create a deliberate northern town extension without compressing the existing residential, farm, river, or freight districts.
- Added a connected 140 × 8-unit commercial avenue at Z=145, a 6 × 20-unit access road from the existing Northline commercial frontage, and a dedicated 7 × 18-unit warehouse loading spur.
- Added Northline Supermarket with a larger enterable interior, aisle shelving, a staffed counter, and a purchasable grocery basket.
- Added enterable Northline Pharmacy and Northline Home Stores with separate stock counters.
- Added public customer parking, a dedicated trade warehouse, marked loading apron, three stock bays, fenced service yard, and an enterable warehouse office.
- Added a perimeter service road from the commercial avenue to the existing farm track, creating a connected delivery route west to the original Northline Goods Depot.
- Added five named workers and two lightweight pedestrian routes using existing NPC and resident-schedule systems.
- Kept ambient yard equipment visual-only and reused existing procedural geometry, portal, shop-counter, and interaction systems. Godot parser/runtime validation remains pending.


## Milestone 050 — Northline commercial logistics

- Added a retail replenishment manager with a five-stage manifest, loading, delivery, and warehouse sign-off workflow.
- Connected supermarket, pharmacy, and home-store purchase counters to individual stock ledgers; purchasing the listed stock item depletes that store's available stock, and a completed delivery replenishes all three stores.
- Added a low-poly visual-only delivery van following the commercial avenue, perimeter road, farm track, and existing Northline Goods Depot junction.
- Added warehouse dispatch, loading, supermarket receiving, and pharmacy/home-store receiving interactions.
- Added a retail logistics HUD line and F5/F9 persistence for delivery progress and store stock.
- Reused existing shop, cash, interaction, and save systems. The delivery van has no collision or physics. Godot parser/runtime validation remains pending.


## Visual production direction

Map expansion is paused while the existing Bell Street vertical slice receives a coherent visual foundation. The player, NPCs, and pedestrians now share a reusable lightweight humanoid appearance with simple walk-cycle motion. See [Visual Foundation and Environment Direction](docs/ART_DIRECTION.md) for the map-asset review and production priorities. This remains a source-level update; launch testing is still required.


## Integrated visual production pass

The current production pass addresses architecture, character presentation, Bell Street, vehicles/camera, and a shared quality gate together. The period-style building helper now adds varied masonry, framed windows, vertical piers and parapets; Bell Street gains curb/crossing/street-furniture details and striped shop awnings. The player and human characters receive additional clothing/face detail and velocity-driven gait. The sedan receives period bodywork details, and the player camera now uses a collision-aware spring arm. Diner and shop interiors gain furniture, shelving and warm lighting. See [Visual Direction](docs/ART_DIRECTION.md) and [Quality Standard](docs/QUALITY_STANDARD.md). Geographic expansion remains paused until the Bell Street vertical slice passes review.

## Milestone 051 — Gameplay usability and vehicle feedback

Added stamina-limited sprinting, toggle crouch, camera shoulder switching, mouse-wheel camera distance adjustment, and a contextual E-key interaction prompt. The HUD now displays stamina, a progressing in-game clock, and player X/Z coordinates. Escape opens a pause menu with resume, save, load, and quit actions. The sedan gains a generated horn tone, toggleable headlights, and a speed/status readout. These additions improve the playable loop without increasing map size.

## Milestone 052 — Regional map and navigation

Added a coordinate-based world map overlay, opened with M. The map plots twelve named destinations across the existing 360 × 360 world, marks the player's live position, and draws a route line to the selected destination. Selecting a destination creates a visible in-world beacon and provides distance, compass bearing, and destination coordinates. The HUD identifies the current region, and visited regions are recorded. Active waypoint and discovery data are included in F5/F9 saves; older save files remain compatible.

## Milestone 053 — The Bell Street Archive

Added a three-chapter narrative quest line centred on Ida Mercer and Bell Street's local history. The chain uses existing public locations and residents alongside a new archive corner in the civic square. Each chapter has ordered objectives, explicit report-back stages, a one-time cash reward, HUD progress, and save/load persistence. The story is focused on community history, public records, and the people who shaped the district.

## Milestone 054 — Character Presentation & Social Recognition

- Added four deterministic period-inspired hat silhouettes (fedora, flat cap, bowler, and no hat) to the shared procedural character kit.
- Added coat hem, lapels, buttons, tie, pocket, and accessory-metal detail.
- Player and named residents receive stable character-specific clothing/hat combinations from their IDs.
- Player crouch state now visually compresses the character model to match the lower collision capsule.
- Improved walk/run animation cadence, eased idle limb return, and added subtle idle breathing for stationary actors.
- Named residents turn toward the nearby player; the scan is throttled to 0.22-second intervals.
- Pedestrians receive stable accessory variants and orient toward their next route segment while pausing.
- Expanded social recognition to 53 named characters, with first-meeting records, repeat familiarity, remembered conversations, and save/load persistence.
- Existing four residential favor chains and relationship scores remain intact.


## Milestone 055 — Vehicle and interior presentation pass

- Rebuilt the sedan cabin as a framed period body with separate windshield/side/rear glazing, visible dashboard, bench seats, steering column and steering wheel.
- Added a collision-aware vehicle SpringArm camera, independent mouse look, adjustable chase distance and subtle steering-aware camera lead.
- Added rolling wheel visuals, brake-lamp response and reverse-lamp response while preserving the existing drive/exit controls.
- Refined reusable interior portals with inset door panels, brass handles and kick plates.
- Added a shared interior finish pass to the diner, Bell Street shops, reading room, café and civic office: rugs, timber skirting, cornices and ceiling rosettes.
- Kept the existing 360 × 360 world bounds and paused geographic expansion while Bell Street quality is reviewed.


## Milestone 056 — Bell Street architectural finish

- Upgraded the three Bell Street retail fronts with a consistent period shopfront kit: stone plinths, pilasters, brass trim, framed display glazing, mullions, striped canvas valances, iron awning brackets and backed timber signboards.
- Added paired wall lanterns using emissive materials rather than additional real-time lights.
- Added low display planters to the shopfronts while keeping the entrance approach clear.
- Refined market canopies with cloth valances, corner edging, crate displays and counter trim.
- Added laid-stone joint lines, perimeter bands, planters and a facade lantern to the civic square.
- No new map area, physics systems, imported assets or save-format changes.

## Milestone 057 — Bell Street streetscape and street furniture

- Added continuous low-profile kerbs and drainage channels to Main Avenue, Northline Street and both connecting streets.
- Added modular sidewalk slab joints, crossing landing pads and visual curb-ramp treatments.
- Added period storm-drain grates, manhole covers, enamel street-name signs and a compact Bell Street Loop shelter.
- Added consistent curbside lighting, benches, bins, a newspaper box, planters and clearer parking/loading bay markings.
- All additions are non-colliding visual geometry; the 360 × 360 world envelope and gameplay/save systems are unchanged.

## Milestone 058 — Period interior architecture kit

- Added a reusable period-room finish kit with timber skirting, picture rails, lower wall panelling, ceiling beams, framed local prints, radiator detailing and warm emissive pendant fixtures.
- Applied the kit across Bell Street shops, café, reading room, civic office and diner, plus residential apartments and selected Northline/Westfield public interiors.
- Kept decorative details non-colliding and used emissive meshes rather than adding realtime lights to every room.


### M059 — Bell Street bespoke interior pass
The Bell Street interior set now has room-specific visual finishing for the grocery, bookshop, tailor, diner, café, reading room, civic office and apartments. New details include stocked display tiers, garment rails, diner service pieces, a café pastry case, book spines, civic mail trays, domestic finishing, portal frames and interior window trim. These additions are non-colliding visual meshes; existing room dimensions, portal destinations, interaction IDs and save data are preserved.


### M060 — Character appearance and animation quality
The shared procedural character rig now has a fuller face assembly, period clothing details, articulated cuffs/shoulder seams, coat tails, trouser creases and shoe soles. Locomotion blends more smoothly between idle, walking, sprinting and crouched movement; residents receive stable skin/hair variants, and nearby named characters turn toward the player with eased rotation. Player shoulder-camera switching is now eased rather than snapping. The system remains mesh-based and asset-free for the Compatibility renderer.

## Milestone 061 — period sedan presentation and driving refinement

The player sedan, parked cars and ambient traffic now share a more coherent mid-century design language. The driveable car gains a detailed grille, front/rear lamp bezels, fender accents, wheel hubs and lug details, beltline chrome, door cards, armrests, seat backs and a more legible dashboard. Parked and traffic cars receive matching roof, hubcap and side-trim accents. Driving input now eases into steering, steering authority tapers at higher speed, and the chase camera adds a restrained cornering roll. Existing controls, vehicle collision, route movement, enter/exit camera handoff, and world geometry remain intact.

## Milestone 062 — Bell Street architectural quality pass

The central town building kit now receives a second, coordinated architectural detail layer: limestone stringcourses, brass-toned shop fascia, paired entrance pilasters, glazed transom panels, upper-floor window mullions and bracketed sills, stepped parapet coping, and compact rooftop service vents. The additions are attached to the existing procedural building shells and preserve the established street layout and collision volumes. This is a quality pass over the existing Bell Street block, not a map expansion.


### M063 — Bell Street architectural variation
The original town-centre building row now uses four deterministic roof-crown variants, varied chimney/vent silhouettes, side-elevation window treatments, masonry corner quoins, a continuous side stringcourse, layered shop-display forms behind the existing glazing, and a finished rear service band. The pass is limited to the existing central block; it does not enlarge the map or alter building collision envelopes.

## Runtime screenshots

GitHub Actions now has a display-backed runtime-capture stage. It launches the actual `scenes/main.tscn` scene with Godot 4.8's Compatibility renderer, waits for the player and camera to initialize, and saves the rendered viewport as `artifacts/bell-street-runtime.png`. The workflow publishes this file as the `mremake-runtime-capture` artifact when a capture is produced. This is a real in-engine viewport capture; it is not concept art. A screenshot is considered verified only when the workflow completes successfully and the artifact is available. The CI capture is a Linux reference image, not a substitute for testing on the target Windows/Intel HD machine.

## M065 — Runtime capture blocker fix

The first display-backed capture exposed a duplicate `_add_period_street_sign` declaration in `scripts/main.gd`. The duplicate declaration prevented the real main scene script from loading, even though the earlier headless scene launch did not surface it. The redundant later helper was removed, preserving the original helper used by the world builder. The capture invocation now selects Godot's dummy audio driver so CI does not depend on a physical sound device.

## M066 — Time-of-day lighting

Bell Street now has a lightweight time-of-day lighting controller tied to the existing in-game clock. Sun angle, direct-light intensity and tint, ambient energy, sky gradient and fog tint update on the clock tick rather than every rendered frame. The Compatibility renderer remains the target; no real-time shadow or post-processing dependency was added.

## M067 — Main-scene type inference correction

The display-backed runtime test exposed several inferred Variant expressions in the large procedural world builder that Godot could not type-check when loading the main scene as a script resource. Explicit float annotations and numeric conversions were added to those procedural geometry calculations. This preserves the generated dimensions and positions while making the script's types explicit.

## M068 — Complete kerb segment typing

The runtime renderer found two additional kerb-segment expressions in the second connector loop that needed explicit numeric typing. Both were corrected using the same float conversion as the first street edge loop.

## M069 — Runtime character and navigation compilation fixes

Display-backed launch exposed two additional typed-array inference errors in resident appearance setup and a missing navigation-summary helper. Character tone values now have explicit Color types, and the navigation manager now emits its existing waypoint summary through a single helper used by waypoint selection and save restoration.


### M070 — Bell Street presentation and HUD refinement
The default HUD now presents a compact district header and essential player/story status, with optional live world-system telemetry on **F1**. Interaction, dialogue and vehicle readouts use bottom-anchored layouts so they remain aligned at different viewport sizes. Daylight sky colour, ambient energy and fog density have been balanced for clearer street readability without adding realtime lights or post-processing.


### M071 — Bell Street street-level finish
Added ten low-cost visual refinements: layered shoulder tailoring, coat-front edging, chest seams, cuff fasteners, shoe toe caps, a rear coat seam, footway stone-course joints, staggered paving seams, curbside drainage grates, and ringed utility covers. These details are visual-only and preserve the existing world footprint and gameplay systems.


## Visual Foundation 072 — Bell Street identity pass

- Central buildings now receive five deterministic period-facade identities, including bay-window, art-deco medallion, balcony, parapet-panel and corner-pier treatments.
- Added floor masonry bands, sash-window rails, downpipes, service boxes, entrance hoods, parapet caps and side-return details.
- Reworked the default-camera south footway with transverse stone courses, staggered joints, shop thresholds, corner bollards, utility covers and restrained street furniture.
- The new details are visual-only; building collision, navigation, world coordinates and gameplay interactions are unchanged.


### M073 — Character articulation refinement
The shared character kit now parents hands to animated arm pivots and shoes, soles and trouser creases to animated leg pivots. Coat tails receive a subtle gait response and settle during idle; collar points, a tie knot and sideburn details improve the period silhouette. These are low-cost mesh changes and retain the existing player/NPC collision shapes and movement controllers.

M074 adds a second architectural depth pass to Bell Street: roof-access housings, rooftop water tanks and supports, capped vents, roof-edge rails, canvas shop canopies, projecting enamel blade signs, and window-box planters. These additions are visual-only and remain inside the existing lightweight procedural building system.

M075 adds deterministic masonry colour variation to Bell Street and a deeper facade construction pass: recessed window reveals, stone jambs and sills, lintels, sash transoms, layered shop plinths, a separate entrance surround, brass address plaques, wall lantern housings, and a continuous shop-level fascia. The pass remains procedural and visual-only.

## M076 — Bell Street civic street composition
The central street now has a paired tree-pit and street-tree treatment, a traditional pillar post box, a glazed telephone kiosk, a public clock, a fire hydrant, a civic notice case, and enamel direction plates. These props are visual-only and preserve existing roads, interactions, and collision.

## M077 — Bell Street shop-window merchandising
The grocery, bookshop, and tailor now have distinct street-facing window exhibits: produce crates and a fresh-daily board; tiered book shelves and a reading lamp; and a tailor's display form, garment rail, and folded fabric. The displays use lightweight procedural meshes and preserve the existing shop entry interactions.


## Latest visual work — M077–M078

- M077 adds business-specific grocery produce, bookshop stock, and tailor window merchandising.
- M077 follow-up corrects two material-type mistakes found by the automated Godot parser.
- M078 adds a ten-part roofline kit to the three Bell Street shops: coping, cornices, varied parapets, chimney stacks and caps, ventilators, roof access hatch, brass pull plate, corner piers, and finial details.
- These additions are lightweight visual geometry; shop entrances, interaction points, collision, and pedestrian routes are unchanged.
- Runtime screenshot publication is accepted only when the GitHub Actions capture step succeeds.


## Latest visual work — M079

- M079 refines Bell Street upper-storey sash windows with layered stone architraves, inner shadow reveals, brass mullions and meeting rails, projecting sills, sill brackets, keystones, apron panels, selected iron guards, and brass corner bosses.
- The pass applies only to upper floors of the central Bell Street building kit; ground-floor shop glazing and entrances are unchanged.
- All details are lightweight visual geometry and do not add collision or change navigation.

### M080 — Corner architecture and side elevations

Bell Street's central buildings now carry their architectural language around the side walls: full-height corner piers, alternating quoins, returned stone/brass stringcourses, recessed side sash windows with joinery and bracketed sills, parapet coping returns, rear rainwater stacks, selected service doors and ventilator panels, and corner lantern plaques. The pass is deterministic, visual-only and restricted to the central-city building set.

### M081 — Masonry and neighbouring-facade transitions

Added a central Bell Street transition pass to make each commercial property read as a separately finished building: recessed party-wall seams, dressed seam beads, returned shop-level plinths and capstones, stepped cornice end blocks, belt-course end stops, entrance threshold stones, selective enamel address tablets and service grilles, plus parapet seam caps. The pass is deterministic, low-poly and visual-only.


### M082 — Bell Street shop entrance identity

The three original Bell Street businesses now have a coordinated entrance-detail kit: paired limestone jambs, a projecting lintel, recessed glazed transom, brass muntins and pull, dark kick plate, individual enamel number and opening-hours plaques, colour-coded trade crests, and a brass display caption rail. These are presentation-only additions; the existing shop interaction targets and interior portals are unchanged.


### M083 — Period timber retail doors

The three Bell Street shop entrances now have visible stained-oak door leaves rather than relying on the entrance surround alone. Each door receives a recessed glazed upper lite, moulded lower panels, brass push plate and key escutcheon, three hinge leaves, a brass threshold strip, and restrained trade lettering in the glass. The door details sit behind the existing M082 hardware and do not alter shop access or interaction logic.


## Milestone 084 — Bell Street retail display finish

Refined the grocery, bookshop, and tailor windows with shared dark display plinths, brass sill beads, pale stone returns, pane-dividing rails, enamel display captions, and business-specific merchandise accents. The grocery receives slatted produce crates and basket silhouettes; the bookshop receives an open-book display, lectern detail, and title cards; the tailor receives garment lapels, buttons, and a shaped presentation plinth. Added restrained display housings, brass corner rosettes, and an upper trim bead. All additions are deterministic, low-poly, non-colliding presentation meshes; shop interactions, doorway clearance, portals, and save data are unchanged.



## Milestone 085 — Bell Street shop approach and footway

Completed the pedestrian approach immediately outside the grocery, bookshop, and tailor. Added a continuous stone forecourt, contrasting perimeter bands, modular paving joints, individual doorway landing pads, brass threshold nosings, three business-specific A-frame boards, a compact newspaper rack, an umbrella stand, and paired cast-iron bollards at the row ends. All additions are deterministic, low-poly, and non-colliding. The existing bus stop, shop entrances, interaction targets, and interior portals are preserved.


### M086 — Bell Square civic fountain

- Added a low octagonal stone fountain with a recessed basin, still-water surface, brass inner rim, stepped pedestal, upper bowl and finial.
- Added eight radial paving inlays and a small Bell Square dedication tablet.
- Kept the fountain decorative and non-colliding; existing square circulation, reading-room access, benches, planters and interaction targets remain unchanged.


### M087 — Bell Square fountain surround

- Added a flush octagonal stone apron, pale perimeter ring and brass inner ring around the M086 fountain.
- Added four approach stones, paired low-backed stone seats with brass end caps, four cast-iron drain grilles with inset bars, and two low lantern plinths.
- Updated the display-backed CI capture camera to frame Bell Square for visual verification; this is a temporary capture transform and does not alter player camera state or saves.
- All new square elements remain decorative and non-colliding.


M087 validation correction: the first display-backed run exposed a material-type mismatch in the new streetscape calls and an inferred seat-coordinate type. Both are corrected in the latest source commit. Fountain radial inlays are raised to the apron surface so they remain visible above the new paving layer. The corrected revision is undergoing a fresh CI run.


### Bell Square civic furniture (M088)
The square's existing public notice point now has a period cast-iron and enamel notice case with three paper notices. A separate oak book-exchange cabinet adds a small community-use landmark near the eastern edge of the square. Both are static, visual-only props.


### Bell Square streetscape finish (M089)
Added two cast-iron litter bins, four low stone bollards, a three-loop bicycle stand, and a small enamel-and-brass wayfinding slab pointing toward the public reading room. All details are visual-only and preserve the existing square interactions and circulation.


### Reading room side elevation (M090)
Finished the exposed east wall with a continuous dressed-stone plinth, upper belt course, projecting cornice, three framed windows with recessed glazing and brass sash details, and a cast-iron rainwater stack with stand-offs and stone shoe. Static presentation geometry only.


### Reading room entrance frontage (M091)
Added paired limestone entrance piers and lintel, oak double doors with recessed glazing and lower panels, brass pulls, a dressed threshold and shallow steps, matching lantern fittings, an enamel civic plaque, and fine threshold/stone-joint details. The existing portal and square circulation remain unchanged; all new geometry is non-colliding.


### Reading room ground-floor facade (M092)
The principal elevation now has a continuous dressed-stone plinth and cap, upper stringcourse, paired end pilasters, framed display-window jambs and lintels, projecting sills with support brackets, brass transoms, vertical iron mullions, and a small civic nameplate. Existing glazing and the entrance portal are retained; additions are static and non-colliding.

### M093 — Reading-room upper facade and roofline
The Bell Street Public Reading Room now has a coordinated upper-floor facade: three framed sash bays, recessed glazing, brass transoms, iron mullions, paired pilasters, recessed masonry panels, a layered cornice, dentil blocks, a raised parapet and two restrained roof ventilators. All additions are static visual geometry with no collision or runtime-system changes.

### M094 — Reading-room roof continuity
The reading room now has a low matte roof deck, aligned front and east roof curbs, a capped east return, a continuous side cornice fascia, a raised roof hatch, louver details on the roof ventilators, and a finished rainwater hopper and downpipe shoe. The work closes the visible front/east roof junction while remaining static and non-colliding.

### M095 — Reading-room material and glazing pass
The public reading room now has stronger material separation across the upper and ground-floor windows: recessed reveals, individually inset panes, restrained reflected highlights, lintel keystones, sill end-caps, upper corner quoins and a shadow course below the cornice. Dedicated low-cost materials distinguish glass, limestone, shadow stone and brass without adding real-time lights or collision.


### M096 — Reading-room entrance joinery
The public reading-room entrance now has layered oak door mouldings, recessed lower panels, brass kick plates and escutcheons, divided upper glazing, hinge leaves, a framed glazed transom, and a finished brass-and-stone threshold. The pass uses static low-poly meshes and dedicated materials; the existing portal, interaction, collision and pedestrian routing are unchanged.


### M097 — Reading-room east elevation finish
The exposed east elevation now has deeper window reveals, pale lintel caps, sill support brackets, a plinth shadow joint and cap, alternating corner quoins, refined downpipe clips and cleanout cover, upper corner drip blocks, and a continuous low stone apron. Existing windows, drainage alignment and all gameplay access remain unchanged.


## M098 — Reading-room rear elevation
The rear wall now continues the civic building's dressed-stone plinth, belt course, sash-window language, service access, corner quoins and returned cornice. The north-facing elevation uses restrained static geometry and shared period materials; it does not alter the building footprint, portal, collision, navigation or save data.


## M099 — Reading-room rear service court
The rear service side now meets the square through a small stone court with modular setts, pale paving accents, low kerbs, a shallow door landing, two low risers, brass nosing, a linear drain and an enamel service plaque. The additions are static visual geometry; the existing public-square routes, building portal, collision and save state are unchanged.


### M100 — Reading-room corner and roof integration
- Unified all four civic reading-room corners with balanced dressed-stone quoins, plinth returns, aligned shadow joints and roof-coping transitions.
- Closed the west and rear roof-curb runs, matched coping thickness, and completed front/rear cornice returns.
- Added restrained corner datum and drip details. All additions are static, low-cost presentation geometry; the building footprint, portals, collision and navigation remain unchanged.


### M101 — Reading-room civic forecourt
- Connected the public reading-room entrance to Bell Square with a broad stone apron and a lighter central approach axis.
- Added framed paving joints, edge bands, a brass threshold inlay, a linear drainage channel with grate bars, flush corner markers and a small civic medallion.
- Kept the entrance portal, fountain route and traversal clear; all additions are static presentation geometry.


### M102 — Bell Square public-realm finish
- Added coordinated stone lamp feet and brass collars, flush bench pads, planter coping and restrained metal inlays.
- Defined the lateral square entries with low granite threshold blocks and iron inset plates.
- Finished the north paving edge with a pale boundary course and a recessed drainage line with brass grate bars.
- All additions are static presentation meshes and preserve the existing square layout and pedestrian routes.


### M103 — Bell Square street-corner transitions
- Added four shallow corner aprons, dressed-stone edge bars and divided sett joints.
- Finished the four outer corners with capped granite transition blocks.
- Added two south-corner drain mouths with brass ribs and four flush brass paving-datum studs.
- Tied the southern corner aprons into the existing perimeter course without closing pedestrian openings.


### M104 — Bell Square side-street frontage
- Added segmented low kerb runs along both lateral edges of the civic square.
- Finished the kerbs with pale dressed-stone coping and fine shadow joints.
- Added recessed linear side drains with brass grate ribs, shallow approach landings, end blocks and flush brass datum plates.
- Kept all pedestrian approaches open; the new details are static and non-colliding.


### M108 — Save integrity and recovery
- Added timestamped, version-two save files with SHA-256 integrity verification.
- Added staged writes and automatic last-known-good recovery backups.
- Added automatic backup recovery when the primary save is damaged, while preserving the valid backup.
- Kept version-one save compatibility and added automated regression coverage to GitHub Actions.

### M109 — Autosave and story checkpoints
- Added silent autosaves every four minutes during active gameplay.
- Added automatic checkpoints after mission and chapter completion.
- Added a final save before quitting from the pause menu.
- Automated regression coverage includes silent autosave mode.


### M110 — Unified Empire Bay Field Journal
- Added a scrollable journal for the main story, side errands, relationships, delivery/freight activities, retail stock and exploration.
- Added live manager summaries and automatic refresh after interactions.
- Added field-journal regression tests to the Godot CI workflow.


### M111 — Persistent community standing
- Added a five-rank community reputation system linked to completed story and side activities.
- Prevents duplicate awards with a persistent unique-event ledger.
- Displays rank progress in the Field Journal and announces rank advancement.
- Saves reputation and event history using save schema version 3 with legacy migration support.



## M112 — Branching story decisions and delayed consequences
**Implemented:** added a two-option narrative decision interface to three Town Chronicle moments: the missing-edition archive, the market history and the reading-room catalogue. Each decision is recorded once, validated against its authored options and saved with the player's campaign. The selected branch changes a later callback in a subsequent chapter; callback delivery is also recorded so it cannot replay after revisiting a location or loading a save. The Field Journal now lists each decision, the selected outcome and whether its later callback remains pending. Decisions use existing interaction points and pause safely while the choice panel is open. Added regression tests for invalid choices, one-time selection, branch-specific callbacks, callback replay prevention and full SaveManager persistence. Existing saves remain compatible because the new save section is optional.


## M113 — Persistent community and ambient consequences
**Implemented:** every narrative branch now has a concrete town-world effect. The selected outcome gives a named resident or civic participant a unique Chronicle memory and a persistent familiarity/relationship increase. Returning to that character produces a branch-aware response instead of a generic greeting. Each outcome also contributes a location-appropriate ambient community event, inserted into the existing low-cost world-activity cycle. Effects are rebuilt from saved story decisions on load, while a saved event ledger prevents relationship rewards from being applied twice. The Field Journal's relationship section now lists affected acquaintances and their Chronicle memories. Added regression coverage for all six branch mappings, idempotent influence, save/load persistence, branch-aware greetings and ambient event scheduling.


### Persistent public Chronicle records (M115)
- The three major story decisions now alter the text permanently displayed at the market noticeboard, reading-room catalogue and Westfield rural post counter.
- Updates appear on both first and repeat visits, survive save/load reconstruction and are listed in the Field Journal.
- All six outcomes are covered by a dedicated Godot regression test.


## Community calendar

The living-town calendar rotates through eight low-cost neighborhood gatherings across Bell Square, Northline, Westfield, Willow Lake and the countryside. Events are announced in the neighborhood HUD and tracked in the Field Journal; they do not spawn costly crowd simulations.


## Resident routines

Residents follow home, garden, lane and community-place phases. Their conversations can acknowledge nearby named locations, while public gathering arrivals are surfaced through the neighborhood HUD.


### M118 — Active community gatherings
The town calendar now runs timed gatherings at authored Empire Bay locations. Nearby residents converge during their public-place schedule phase, attendance is counted once per resident, the Field Journal reports active-event status and residents resume regular routes when gatherings end. Calendar notices are integrated into the existing low-cost ambient activity system.


### M119 — Resident activity routines
Residents now perform phase-specific idle activities, face their destinations and activity focus points, and reference their current routine in conversation. Live community gatherings temporarily switch nearby residents into socializing poses before their normal routine resumes. The Field Journal includes active resident schedule summaries.


### M120 — Living pedestrian encounters

Passing pedestrians can now pause for short friendly greetings with nearby named residents. Both characters face one another, use temporary socializing activity poses, and resume their routines after the encounter. Pair cooldowns prevent repetitive greetings, and the lightweight encounter manager avoids crowd spawning and navigation-mesh costs.


### M121 — Signal-aware crossings and traffic yielding
Bell Street now includes two scheduled pedestrian crossing routes. Walkers wait for the vehicle red phase, cross the marked road in a controlled segment, and clear the crossing before traffic resumes. Civilian cars yield to active crossings and maintain a lightweight following gap; the town bus also yields. The crossing logic uses the existing traffic-light cycle and lightweight group checks rather than navigation meshes or physics-heavy traffic simulation.
