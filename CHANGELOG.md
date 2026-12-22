# Changelog

## 001 — Foundation restart

- Added Godot project configuration, main scene, procedural street blockout, and third-person controller.

## 002 — NPC interaction

- Added three named NPCs with individual dialogue and repeat-conversation lines.
- Added E-key camera-ray interaction and an on-screen dialogue panel.

## 003 — First mission loop

- Added a mission manager with mission-state and objective tracking.
- Added "A Favor for the Neighborhood", a community noticeboard interaction, and a J-key mission journal.
- Implemented Space jump.

## 004 — Vehicle traversal

- Added a reusable drivable sedan with enter/exit interaction.
- Added player-to-vehicle camera and control handoff.
- Added arcade acceleration, reverse, steering, coasting, and braking.
- Added the vehicle to the initial district blockout.

## 005 — Interiors and save/load

- Added a reusable portal script and a walkable diner interior blockout.
- Added an exterior entrance and interior return portal.
- Added local JSON save/load for player transform, mission progress, and cash.
- Bound F5 to save and F9 to load.

## 006 — Streetscape and atmosphere

- Added road asphalt, dashed lane markings, sidewalks, and a paved diner approach.
- Added street lamps and benches to make the blockout feel inhabited.
- Added a lightweight procedural dusk environment with ambient sky lighting and distance fog.
- Kept street lights shadow-free to reduce rendering overhead.

## 007 — Pedestrian routines

- Added four named sidewalk residents following looping waypoint routes.
- Added walking, waypoint pauses, facing direction, and repeatable ambient conversations.
- Kept pedestrian visuals and movement deliberately lightweight for the Compatibility renderer.

## 008 — District expansion

- Added a connected secondary street, sidewalks, and a connector to the original avenue.
- Built three named storefront exteriors with distinct awnings, display windows, and signage.
- Added the Bell Street clock landmark.
- Added reusable E-key inspection/browse interactions with contextual first-visit and repeat dialogue.

## 009 — Shop interiors and local services

- Added enterable interiors and return portals for all three Bell Street storefronts.
- Added shop counters and purchasable bread, a district guidebook, and a wool overcoat.
- Added cash checks, duplicate-purchase prevention, and inventory tracking.
- Extended save/load data to preserve purchased items.


## 010 — Living neighborhood economy

- Added a live wallet display and I-key inventory panel.
- Added three shopkeeper characters with contextual dialogue.
- Added a neighborhood parcel errand with a $12 reward and saved progress.
- Extended save data for errand progress while retaining compatibility with older saves.


## 011 — Residential district

- Expanded the walkable district northward with a dedicated residential lane.
- Added Miller House, Parker Apartments, and Holloway Flats with distinct exterior signage and details.
- Added three enterable, furnished home interiors with E-key return portals.
- Added mailbox and interior inspection interactions.
- Expanded the ground collision footprint to cover the new streets.


## 012 — Residential life

- Added three named home residents with contextual dialogue.
- Added Walter Price, the residential caretaker.
- Added a shared community garden, seating, and an E-key inspection interaction.
- Reused existing NPC and world-interactable systems to keep the build lightweight.


## 013 — Resident daily schedules

- Added a lightweight repeating neighborhood schedule with home, garden, and lane phases.
- Connected the four residential characters to distinct schedule locations.
- Added an on-screen neighborhood activity status label.
- Kept schedule updates low-frequency and avoided pathfinding/navigation overhead.


## 014 — Neighborhood social system

- Added persistent relationships with the four residential characters and clear trust tiers.
- Added an R-key relationship panel.
- Added Walter's one-time garden-care favor with a three-step conversation/inspection loop.
- Saved relationship and favor progress through the existing F5/F9 system.


## 015 — Resident memories and personal favors

- Added a unique neighborhood favor for each of the four residential characters.
- Added saved shared memories and relationship-aware resident dialogue.
- Updated the relationship panel to show each character's latest memory and active favor step.
- Extended save migration to retain Walter's previous Milestone 014 favor progress.


## 016 — Living neighborhood activity

- Added a phase-aware neighborhood activity manager with ambient resident and storefront events.
- Added timed social moments around the garden and residential lane.
- Added storefront status signs that update with the neighborhood routine.
- Added a dedicated HUD activity line to keep ambient updates separate from player dialogue.


## 017 — Public square and reading room

- Added a civic square with benches, lamps, and a public notice case.
- Added an enterable public reading room with tables, bookcases, and return portal.
- Added catalogue and community book exchange interactions.


## 018 — Town café and public life

- Added The Corner Cup café beside the public square, including a paved approach and storefront signage.
- Added a furnished, enterable café interior with a counter, display, tables, and seating.
- Added menu and town-calendar interactions.
- Added three named civilian characters with original dialogue.
- Reused existing procedural geometry, NPC, and portal systems.


## 019 — Civic office and town routines

- Added the Bell Street Post & Civic Office with an enterable, furnished interior.
- Added public service counter, mail sorting shelves, waiting area, information board, and exterior post box.
- Added civic clerk Evelyn Ward, courier Thomas Gray, and news vendor Ada Finch.
- Added lightweight public-district movement routines for the courier and news vendor.


## 020 — Bell Street Market

- Added a paved open-air market square with three covered stalls for produce, flowers and garden supplies, and household goods.
- Added stall browsing interactions and a public market noticeboard.
- Added three named stallholders and two additional pedestrian route loops around the market.
- Used existing lightweight procedural geometry and interaction systems.


## 021 — Bell Street Loop transit

- Added four bus shelters with route markers and stop-information interactions.
- Added an autonomous low-poly bus following a continuous town loop with timed stops.
- Added live transit status to the HUD.
- Kept transit movement lightweight and non-blocking.


## 022 — Town traffic

- Added four civilian cars circulating around the connected town street loop.
- Added simple low-poly vehicle models and distinct paint colors.
- Added periodic traffic status to the HUD.
- Kept traffic actors lightweight and non-colliding.


## 023 — Junctions and pedestrian crossings

- Added timed red, amber, and green traffic signals at key junctions.
- Made ambient civilian traffic wait at controlled points until the green phase.
- Added zebra-style pedestrian crossings across the district's main road junctions.
- Added live signal-phase information to the HUD.


## 024 — Parking and roadside life

- Added three marked off-street parking areas around the civic district, market, and residential lane.
- Added five parked civilian cars, including a marked taxi, using a reusable visual-only vehicle script.
- Added parking signs, street bins, a newspaper box, planters, and pedestrian bollards.
- Kept parked vehicles non-colliding and physics-free.


## 025 — Northline Service station

- Extended the west approach of Main Avenue and added a connecting service-station access lane.
- Added Northline Service with forecourt canopy, two decorative pumps, service-hours board, and workshop frontage.
- Added an enterable service office with a counter, maintenance records, and mechanic Leon Mercer.
- Reused existing procedural geometry, NPC dialogue, and interior portal systems.
- Godot parser/runtime validation remains pending.


## 026 — Northline countryside settlement

- Added a rural road branching from the west approach of Main Avenue and connecting to a compact hamlet.
- Added a farmhouse, general store, barn, old stone well, cultivated plot, roadside trees, and timber fencing.
- Added local residents Mabel Carter and Elias Ford with contextual dialogue.
- Added an enterable furnished farmhouse interior, kitchen-note interaction, and return portal.
- Reused existing procedural geometry and interaction systems; Godot parser/runtime validation remains pending.


## 027 — Northline farmland and orchard

- Expanded the ground/collision footprint to 280 × 280 units.
- Added an eastbound farm track connecting Northline Hamlet to the wider countryside.
- Added two crop fields with visible rows, an orchard, roadside details, and a farm packing shed.
- Added inspection interactions for the fields, orchard, shed, and track sign.
- Added rural residents Graham Pike and Iris Bell.
- Reused lightweight procedural geometry and existing interaction helpers; Godot parser/runtime validation remains pending.


## 028 — Countryside life and produce collection

- Added a farm-lane spur connecting the Northline track to a dedicated produce collection yard.
- Added a marked sorting/loading area, weighing table, stacked produce crates, and an interactive delivery board for Bell Street Market collections.
- Added independent repeating rural routines for Graham Pike and Iris Bell using the existing lightweight resident schedule controller.
- Kept the new props visual-only where possible and reused existing procedural world systems.
- Godot parser/runtime validation remains pending.


## 029 — Willow Run riverside route

- Added the Willow Run waterway and a raised timber-and-stone bridge carrying the farm track across it.
- Added a riverside walking path, Willow Bend rest stop, bench, trees, and a countryside route marker.
- Added inspection and information interactions for the bridge, waterway, and rest stop.
- Reused existing lightweight procedural geometry and interaction systems; Godot parser/runtime validation remains pending.


## 030 — Willow Lake lakeside settlement

- Added a new lake destination and a connecting rural lane from Northline Hamlet.
- Added a cabin, fishing hut, timber dock, and tied visual-only rowboat.
- Added a scenic overlook, shore route board, benches, trees, and contextual inspection interactions.
- Added Caleb Turner and Nora Whitaker with lightweight lakeside daily routines.
- Reused existing procedural geometry, NPC, interaction, and resident-schedule systems.
- Godot parser/runtime validation remains pending.


## 031 — Northline woodland trail

- Added a woodland access lane from Northline Hamlet and a marked forest footpath.
- Added a ranger cabin, forest clearing, resting bench, route markers, and additional trees.
- Added contextual inspection points for the cabin, trail, clearing, and waymarker.
- Added Martin Hale and Sylvia Reed with lightweight daily routines.
- Reused existing procedural geometry, NPC, interaction, and resident-schedule systems.
- Godot parser/runtime validation remains pending.


## 032 — Ridgeview Lodge and mountain road

- Added a winding mountain road and a hilltop plateau in the western countryside.
- Built Ridgeview Lodge, its veranda, visitor notice, and a scenic valley lookout.
- Added hillside vegetation, roadside details, benches, and contextual exploration interactions.
- Added Eleanor Finch and Daniel Cross with lightweight daily routines.
- Reused existing procedural geometry, NPC, interaction, and resident-schedule systems.
- Godot parser/runtime validation remains pending.


## 033 — Bell Street East railway

- Added a northern railway loop, rails, sleepers, and Bell Street East passenger station.
- Added a covered platform, waiting area, station building, timetable board, and pedestrian access.
- Added a visual-only passenger train controller with a repeating route and station boarding pause.
- Added railway service announcements to the HUD.
- Added Harold Bennett and Lily Morgan as station-area residents.
- Godot parser/runtime validation remains pending.


## 034 — Northline Fields station and freight yard

- Extended the railway into the rural farm district.
- Built Northline Fields passenger platform with shelter, benches, and timetable information.
- Added a freight yard, goods shed, loading apron, stacked supplies, and a stationary freight wagon.
- Added station, farm path, freight yard, shed, and wagon inspection interactions.
- Added Ruth Calder and Owen Price as new rural railway characters.
- Godot parser/runtime validation remains pending.


## Milestone 035 — Northline railway operations

- Extended the rural railway to the farm-track crossing and completed a passenger route that calls at both Bell Street East and Northline Fields.
- Added a short reinforced drainage bridge beneath the countryside track.
- Built a rural signal cabin, fixed branch signal heads, and contextual railway inspection points.
- Added a marked farm-road level crossing with warning posts and striped visual barrier arms.
- Kept railway props lightweight and visual-only; no new physics, animation timers, or dependencies.
- Godot parser/runtime validation remains pending.


## Milestone 036 — Northline freight operations

- Added covered loading dock, marked produce pallet bays, handling trolley, and freight manifest interaction.
- Added a four-step freight dispatch inspection with Owen Price and a one-time $20 reward.
- Persisted freight job progress in F5/F9 saves with backward-compatible defaults.
- Godot parser/runtime validation remains pending.


## Milestone 037 — Northline goods depot and countryside logistics

- Added the Northline Goods Depot with covered receiving, storage bays, delivery truck, and depot staff.
- Connected the depot to the farm track and Northline Fields station approach.
- Added a persistent stock-audit activity and a one-time $15 reward.
- Godot parser/runtime validation remains pending.


## Milestone 038 — Northline rural delivery loop

- Added the signed rural delivery route, produce turnout, and Northline Hamlet delivery stop.
- Added two rural civilians with lightweight routines.
- Added a persistent two-stop delivery activity and one-time $18 reward.
- Extended freight save data; Godot parser/runtime validation remains pending.


## 039 — Northline countryside visitor centre

- Added the countryside visitor centre with an enterable information hall, reception, seating, regional map, and destination brochures.
- Added signed access, visitor parking, picnic shelter, public facilities, drinking fountain, and bicycle racks.
- Added regional route information for countryside destinations and passenger rail connections.
- Added two visitor-centre civilians with lightweight daily routines.
- Godot parser/runtime validation remains pending.


## 040 — Willow Lake recreation and nature loop

- Added a west-bank walking trail, north-shore recreation green, birdwatching shelter, and nature guide.
- Added trail markers, benches, lighting, and public route interactions.
- Added two lakeside civilians with lightweight daily routines.
- Godot parser/runtime validation remains pending.


## 041 — Ridgeview Meadow Wildlife Reserve

- Added a meadow and pond wildlife reserve connected to the Northline mountain road.
- Added a short nature trail, raised observation deck, screened hide, and habitat/survey information points.
- Added static low-poly bird visuals and woodland-edge landscaping.
- Added two wildlife-themed civilians with lightweight daily routines.
- Godot parser/runtime validation remains pending.


## 042 — Pine Hollow Campground

- Added a new campground and signed access road branching from Ridgeview Lodge.
- Added two cabins, three tent pitches, reception, communal shelter, wash facilities, and a shared fire circle.
- Added a countryside walking link and two campground civilians with daily routines.
- Godot parser/runtime validation remains pending.


## 043 — Northline Countryside Road Network

- Added a rural road connector between Pine Hollow Campground and Ridgeview Meadow Wildlife Reserve.
- Added route markers and information points at the hamlet, mountain road, lodge, campground, and reserve junctions.
- Added bend markers, lighting, and roadside landscaping.
- Godot parser/runtime validation remains pending.

## 044 — Westfield countryside homesteads

- Added a signed residential lane and three connecting property driveways in the western countryside.
- Built three distinct farmstead plots with farmhouses, barns, kitchen gardens, fences, trees, mailboxes, and property signs.
- Added three household residents with lightweight daily routines and property inspection interactions.
- Retained the 280 × 280 world footprint and existing procedural systems.
- Godot parser/runtime validation remains pending.

## 045 — Westfield community and rural services

- Added Westfield School, an enterable classroom, school noticeboard, and school term information.
- Added Westfield Community Hall with an enterable meeting room, register, and public gathering furniture.
- Added a covered rural post point with household mail sorting, parcel shelf, and collection notice.
- Added a community green, event notice case, benches, trees, and pedestrian paths linking the homesteads to public services.
- Added Ellis Cottage and Finch Cottage with gardens, mailboxes, and two new residents.
- Added three service staff and lightweight daily routines for all five new civilians.
- Kept the world footprint at 280 × 280 units. Godot parser/runtime validation remains pending.

## 046 — Northline Rural Link

- Added a rural shuttle connecting Bell Street, Northline Hamlet, the lower mountain junction, and Westfield.
- Added six covered bus stops and a regional route information board.
- Added a marked pedestrian link between the Northline Hamlet stop and settlement lane.
- Added configurable bus destination signage to the shared town bus controller.
- Preserved the existing Bell Street Loop and 280 × 280 world footprint.
- Godot parser/runtime validation remains pending.



## 047 — Northline town expansion

- Extended the hamlet road south to a new town grid and added an east-west commercial street connected to the farm track and visitor-centre access.
- Added Northline Town Square, civic notice case, benches, street lighting, public drinking fountain, and public facilities.
- Added Northline Town Hall with an enterable meeting room and public register.
- Added enterable bakery, café, and hardware shop interiors with local counter items.
- Added five named civilians with schedule-driven routines and two pedestrian routes.
- Extended the Northline Rural Link to Northline Town Square and added the corresponding bus stop.
- Kept the existing 280 × 280 world envelope and lightweight Compatibility-renderer approach.
- Godot parser/runtime validation remains pending.


## 048 — Northline residential quarter

- Added a new residential street and farm-track access spur east of Northline's town centre.
- Added four enterable homes with separate interiors, entrance/exit portals, mailboxes, kitchen gardens, fences, and trees.
- Added a shared neighbourhood green, noticeboard, and mail kiosk.
- Added four household residents with daily routines and two pedestrian loops.
- Added a pedestrian connection from the residential quarter to Northline Town Square.
- Retained the 280 × 280 world footprint and existing lightweight procedural systems.
- Godot parser/runtime validation remains pending.


## 049 — Northline commercial and industrial district

- Expanded the world ground plane and collision to 360 × 360 units to support the next connected northern district.
- Built a commercial avenue, access connector, customer frontage walk, and dedicated warehouse loading spur.
- Added an enterable supermarket with aisle shelving and a grocery counter item.
- Added enterable pharmacy and home-goods storefronts with purchasable stock.
- Added public parking, a dedicated trade warehouse, loading apron, stock bays, service yard, and warehouse office.
- Connected the new commercial avenue to the existing farm track and Northline Goods Depot using a perimeter service road.
- Added five new civilians with schedule-driven routines and two pedestrian routes.
- Reused existing procedural geometry, shop, portal, NPC, and schedule systems.
- Godot parser/runtime validation remains pending.


## 050 — Northline commercial logistics

- Added a retail replenishment manager and five-stage dispatch/receiving/sign-off workflow.
- Connected shop purchase counters to per-store stock ledgers and replenishment.
- Added an autonomous visual-only delivery van linking the warehouse, commercial district, farm track, and existing goods depot.
- Added dispatch and shop receiving interactions plus a retail status HUD.
- Persisted delivery progress and store stock through F5/F9 saves.
- Godot parser/runtime validation remains pending.


## Visual Foundation 001 — Character silhouettes and production direction

- Replaced the player capsule render with a low-poly humanoid made from lightweight procedural meshes.
- Added a reusable character appearance component shared by the player, stationary NPCs, and pedestrians.
- Added velocity-driven limb swing for a basic walk cycle without skeletal animation.
- Preserved movement, collision, camera, interaction, dialogue, and save systems.
- Added an environment asset review and art-direction document. No reviewed free assembled map directly matches the mid-century setting, so the current world geography remains canonical while the visual kit is rebuilt.
- Godot runtime verification is still required.


## Visual Foundation 001 — Character presentation and environment direction

- Added a shared procedural humanoid appearance for the player, NPCs, and pedestrians, with velocity-driven limb motion.
- Added a reusable period-style façade treatment to the building helper: varied masonry tones, framed windows, stone base, doors, and cornices.
- Consolidated the permanent HUD into a compact translucent panel.
- Reviewed free assembled-map candidates and documented why none is a direct match for the mid-century setting.
- Added a Godot 4.8 headless CI workflow; its first execution is pending.


## Integrated Visual Production Pass

- Expanded the shared period façade kit with varied masonry, stone base trim, framed windows, vertical piers and parapets/cornices.
- Added Bell Street curb details, zebra crossing, striped shop awnings, street signs, hydrants, bins and planters.
- Added clothing/face details to the shared character appearance and strengthened lightweight velocity-driven gait motion.
- Improved player acceleration/friction and added a collision-aware spring-arm third-person camera with speed-responsive FOV.
- Upgraded the sedan with a distinct hood/trunk, roof, chrome bumpers and grille, head/tail lamps, running boards, door handles and mirrors.
- Dressed the diner and shop interiors with booths, menu board, shelving and warm practical lighting.
- Added `docs/QUALITY_STANDARD.md`; future map expansion is gated on the Bell Street vertical slice passing the standard.

## 051 — Gameplay usability and vehicle feedback

- Added stamina-limited sprinting with automatic recovery.
- Added toggle crouching with adjusted capsule and camera height.
- Added third-person shoulder switching and mouse-wheel camera zoom.
- Added contextual E-key interaction prompts from a short camera ray scan.
- Added an Escape pause menu with resume, save, load, and quit controls.
- Added a progressing in-game clock and player world-coordinate HUD readout.
- Added vehicle speed/headlight status, toggleable forward headlights, and a generated horn sound.
- Kept changes compatible with the procedural world and low-cost Compatibility renderer.

## 052 — Regional map and navigation

- Added a coordinate-based regional map overlay with twelve named destinations.
- Added live player-position plotting and a route line to the selected destination.
- Added destination selection, a 3D waypoint beacon, distance and compass-bearing readouts.
- Added automatic region identification and a visited-region discovery log.
- Persisted the selected waypoint and discovered regions in F5/F9 saves.
- Preserved compatibility with earlier save files.

## 053 — The Bell Street Archive

- Added a three-chapter story campaign with twelve ordered objectives.
- Added Ida Mercer and a small civic-square archive display.
- Connected story objectives to existing market, civic office, and reading-room interactions.
- Added one-time chapter rewards totalling $70.
- Added story HUD progress and save/load support with backward-compatible defaults.

## 054 — Character Presentation & Social Recognition

- Expanded procedural character clothing with period-inspired hat variants and jacket details.
- Added crouch-aware visual posing, improved locomotion cadence, and idle breathing.
- Added close-range NPC player-facing behavior and improved pedestrian route-facing.
- Added persistent acquaintance records and repeat-recognition dialogue for 53 named characters.


## 055 — Vehicle and interior presentation pass

- Reworked the sedan cabin with separate glazing, structural pillars, roof, dashboard, seats and steering wheel.
- Added a collision-aware chase camera with independent mouse look, wheel zoom and subtle steering lead.
- Added speed-driven wheel rotation and responsive brake/reverse lamps.
- Improved reusable portal door detailing with brass hardware and inset panels.
- Added a common period interior finish kit to Bell Street's core enterable locations.
- Kept world dimensions, existing save data and Compatibility renderer unchanged.


## 056 — Bell Street architectural finish

- Added a cohesive period shopfront finish to Bell Street's grocery, bookshop and tailor: stone plinths, pilasters, brass window framing, striped awnings, iron-look brackets and backed signboards.
- Added low shopfront planters and emissive wall lantern props.
- Improved market canopy edges and stall display silhouettes with valances, crate stacks and counter trim.
- Refined the civic square with stone joint lines, perimeter bands, planters and facade lighting details.
- Kept map bounds, gameplay systems and save data unchanged.

## 057 — Bell Street streetscape quality pass

- Added continuous kerbs, drainage channels and modular sidewalk joints across the Bell Street street network.
- Added crosswalk landing treatments, curb ramps, storm drains and manhole covers.
- Added period street-name signs, a Bell Street Loop bus shelter and coordinated street furniture.
- Refined parking/loading markings and secondary-street lamp placement without adding real-time lights.
- Preserved map bounds, save data, gameplay interactions and the Compatibility renderer.

## 058 — Period interior architecture kit

- Added reusable timber skirting, picture rails, wall panelling, ceiling beams, framed prints and radiator details.
- Added warm emissive pendant fixtures without multiplying realtime light sources.
- Applied the kit to Bell Street commercial/public interiors, residential apartments and selected Northline/Westfield rooms.
- Kept decorative geometry non-colliding and preserved portals, interaction IDs and save data.


## M059 — Bell Street bespoke interiors
- Added distinct grocery, bookshop and tailor display detailing.
- Added diner service stools/table pieces and café pastry/coffee counter details.
- Added reading-room shelf stock and table lamps; civic-office mail sorting details.
- Added domestic finishing to the three Bell Street apartments.
- Added consistent portal jambs/thresholds and interior window trim.
- Kept additions visual-only and non-colliding; no gameplay/save schema changes.


## M060 — Character presentation
- Expanded the shared procedural humanoid with facial features and a grouped head pivot.
- Added coat tails, collar/pocket detailing, cuffs, shoulder seams, trouser creases and shoe soles.
- Improved idle/walk/run/crouch blending, limb easing, torso lean and head motion.
- Added deterministic skin and hair variation for named residents and pedestrians.
- Smoothed resident attention turns and player shoulder-camera transitions.

## M061 — Vehicle presentation and driving refinement

- Added period-inspired grille bars, front/rear lamp bezels, fender accents and beltline chrome to the driveable sedan.
- Added hubcaps and lug details to the player, parked and traffic cars.
- Improved visible cabin depth with door cards, armrests, seat backs and dashboard gauge details.
- Matched parked and traffic vehicle roof/side trim to the updated sedan visual language.
- Smoothed steering input, reduced steering authority progressively at higher speed, and added subtle chase-camera cornering roll.
- Preserved existing collision dimensions, driving controls, camera handoff, traffic routes, world coordinates and save data.

## M062 — Bell Street architectural quality pass

- Added a coordinated facade detail layer to the existing procedural building kit.
- Added limestone stringcourses, brass fascia accents, entrance pilasters and transom glazing.
- Added upper-floor window mullions and bracketed stone sills.
- Added stepped parapet coping and compact rooftop service vents.
- Preserved building footprints, collision, streets, portals, interactions, save data and map bounds.


## M063 — Bell Street architectural variation
- Varied the central block's roof crowns and skyline with four deterministic architectural profiles.
- Added chimneys, rooftop vents, side windows, masonry corner quoins and side stringcourses.
- Added layered storefront display silhouettes and finished rear service elevations.
- Kept all details non-colliding and confined to the existing central town-centre buildings.

## 064 — Real in-game screenshot pipeline

- Added a Godot SceneTree capture runner that launches the actual main scene and saves its rendered player-camera viewport.
- Added a display-backed GitHub Actions stage using Xvfb and Mesa with the Compatibility renderer.
- Published successful captures and a provenance manifest as the `mremake-runtime-capture` workflow artifact.
- Kept runtime screenshot verification separate from headless parsing and scene-launch validation.

## 065 — Runtime scene-load correction

- Removed a duplicate street-sign helper declaration that blocked loading the real main scene during display-backed execution.
- Configured CI capture to use the dummy audio driver in environments without sound hardware.

## 066 — Dynamic time-of-day lighting

- Added clock-driven sun position, daylight intensity, ambient lighting, sky gradient and fog color transitions.
- Kept updates event-driven from the existing world-clock tick for low-end rendering efficiency.

## 067 — Main scene script typing

- Added explicit numeric types to procedural geometry expressions that failed script loading during display-backed runtime capture.

## 068 — Complete kerb geometry typing

- Applied explicit floating-point types to the remaining connector kerb segment calculations discovered by runtime verification.

## 069 — Runtime script compilation

- Explicitly typed NPC and pedestrian appearance palette values.
- Restored the navigation summary helper used by waypoint changes and save loading.


## M070 — Bell Street presentation and HUD refinement

- Compact district HUD with essential status shown by default and optional F1 telemetry.
- Responsive bottom anchoring for interaction, dialogue and vehicle readouts.
- Clearer daylight sky, ambient illumination and atmospheric fog balance without increasing realtime lighting cost.


## M071 — Bell Street street-level finish

- Added six tailoring details to the shared character visual kit.
- Added footway courses, staggered paving joints, curbside grates and ringed utility covers.
- Kept all new street details visual-only and low-cost.


## 072 — Bell Street facade identity and public realm

- Added five distinct central-building facade identities to reduce repeated silhouettes.
- Added masonry floor bands, sash-window rails, downpipes, service boxes, entrance hoods, parapet caps and side-return details.
- Added foreground footway stone courses, staggered paving joints, shop thresholds, cast-iron bollards, utility covers and curbside street furniture.
- Kept all new geometry visual-only and compatible with the Compatibility renderer.


## M073 — Character articulation refinement

- Parent hand meshes to the animated arm pivots so they follow arm swing.
- Parent shoes, soles and trouser creases to the corresponding leg pivots.
- Add restrained counter-swing to coat tails with smooth idle settling.
- Add small sideburn, tie-knot and collar-point details to the shared character kit.
- Preserve existing movement, collision, camera, NPC scheduling and save behaviour.

## M074 — Bell Street architectural depth pass
- Added ten lightweight architectural details across the central building variants: roof-access housings, rooftop water tanks and supports, capped vents, roof-edge rails, canvas canopies, brass canopy edges, support brackets, projecting blade signs, and window-box planters.
- Kept additions visual-only and compatible with the existing procedural building kit.

## M075 — Bell Street facade depth and material variation
- Introduced five deterministic central-block masonry tones.
- Added ten facade-depth treatments covering recessed windows, stone joinery, transoms, shop plinths, entrance surrounds, address plaques, lantern housings and fascia detailing.
- All details remain attached to existing procedural building bodies.

## M076 — Bell Street civic street composition
- Added paired street trees in stone-edged pits.
- Added period public fixtures: pillar post box, telephone kiosk, clock, hydrant, civic notice case, and corner direction plates.
- No gameplay IDs, collision geometry, roads, or navigation routes changed.

## M077 — Bell Street shop-window merchandising
- Added distinct grocery, bookshop, and tailor window displays with period-appropriate props.
- Added a shared brass display rail.
- Fixed M076 capture-stage GDScript typing and material argument errors in the street-composition pass.


## 078 — Bell Street roofline differentiation

- Added ten roofline details across the grocery, bookshop, and tailor: coping, cornice, distinct parapet profiles, chimney stacks, chimney caps, ventilators, roof hatch, hatch pull plate, corner piers, and finial.
- Preserved the existing storefronts, shop entrances, interaction targets, and walkable space.
- Fixed two M077 material-type errors found by the Godot parser.


## 079 — Upper-storey sash-window detail

- Added layered upper-floor window frames, shadow reveals, brass sash joinery, stone sills and brackets, keystones, apron panels, selective iron guards, and brass corner accents across Bell Street's central building kit.
- Kept the retail ground floor, collision, and navigation unchanged.

## M080

- Completed the Bell Street side-elevation and corner-detail pass with wrapped quoins, corner piers, returned stringcourses and parapet coping.
- Added recessed side sash assemblies, stone sills/brackets, rear rainwater stacks, selected service-door/ventilator variants, and corner lantern plaques.
- Kept the additions deterministic, low-poly and visual-only; no collision or gameplay geometry changed.

## M081

- Refined central Bell Street property boundaries with recessed party-wall seams, dressed seam beads and returned plinths.
- Added cornice/belt-course end treatments, threshold stones, address tablets, selected service grilles and parapet seam caps.
- Kept the pass deterministic, low-poly and visual-only.


## M082

- Finished the three Bell Street shop entrances with limestone jambs, lintels, transom glazing and brass muntins.
- Added door pulls, kick plates, enamel number and opening-hours plaques, trade crests and display caption rails.
- Preserved existing shop interactions, portals, collision and save data.


## M083

- Added stained-oak door leaves, glazed upper lites, moulded lower panels and oak framing to the three Bell Street shops.
- Added brass push plates, key escutcheons, hinge leaves, threshold strips and restrained trade lettering.
- Preserved existing shop access and gameplay interaction logic.


## 084 — Bell Street retail displays

- Refined all three storefront windows with brass-framed display bays, enamel captions, and stone returns.
- Added business-specific grocery, bookshop, and tailor display details.
- Added restrained brass display fittings and trim without new collision, lighting, interaction, or save systems.


## 085 — Bell Street public footway

- Added a continuous paved shop forecourt with modular joints and stone entrance landings.
- Added three period retail A-frame boards, a newspaper rack, umbrella stand, and cast-iron bollards.
- Preserved existing shop access, public transport stop, and interaction systems.


## M086 — Bell Square civic fountain

- Added a low octagonal fountain with layered stone basin, still-water insert, brass rim, pedestal, upper bowl and finial.
- Added eight radial paving inlays and a Bell Square dedication tablet.
- Preserved public-square circulation, reading-room access, interactions and save data.


## M087 — Bell Square fountain surround

- Added an octagonal paving apron, stone and brass rings, four approach stones, paired stone seats, drain grilles, lantern plinths and brass paving studs.
- Changed the runtime capture framing to show Bell Square and its fountain rather than the default Bell Street spawn view.
- Preserved gameplay camera behaviour, collision, interaction targets, portals, navigation and save data.


### M087 validation correction

- Fixed fountain-surround color argument typing and explicit seat-coordinate typing.
- Raised radial fountain inlays to remain visible above the apron.
- Fresh Godot CI validation pending.


## M088 — Bell Square civic information and book exchange
- Added a stone-footed, cast-iron public notice case with enamel header, protective canopy, brass lower rail, and three individually framed notice sheets.
- Added a compact oak book-exchange cabinet with enamel identification, brass pull, and return-by plaque at the eastern edge of the square.
- Kept all new furniture visual-only and lightweight; existing notice interaction and pedestrian routes remain unchanged.
- Godot 4.8 import, headless launch, and runtime capture are tracked by the M088 CI run.


## M089 — Bell Square streetscape finish
- Added two detailed cast-iron litter bins with raised lids, brass trim, and enamel civic marks.
- Added four low stone bollards with brass cap details to articulate the north approach.
- Added a three-loop cast-iron bicycle stand and a low enamel-and-brass reading-room direction marker.
- Preserved existing public-square interactions and pedestrian circulation; all new geometry is visual-only.


## M090 — Reading room side elevation
- Added a dressed-stone plinth, upper belt course, and projecting cornice to the exposed east elevation.
- Added three recessed side windows with stone surrounds, sills, brass vertical sash dividers, and transom rails.
- Added a cast-iron rainwater stack with stand-off brackets and a stone rain shoe.
- Kept all additions static and non-colliding.


## M091 — Bell Square reading-room entrance frontage
- Framed the public reading-room entrance with paired limestone piers, a dressed lintel, and a brass crown course.
- Added oak double doors with recessed glazing, moulded lower panels, brass pull plates, and handles.
- Added a stone threshold, shallow approach steps, paired lantern fittings, and an enamel civic plaque.
- Preserved the existing portal destination, interaction wiring, collision and square circulation; all new details are non-colliding.


## M092 — Reading-room ground-floor facade
- Added a dressed-stone plinth, cap course, and upper stringcourse across the principal frontage.
- Added paired end pilasters, stone window surrounds, lintels, sills, and sill brackets.
- Added brass transom rails, iron mullions, and a small civic nameplate.
- Preserved the existing window glazing, M091 entrance and portal, and pedestrian circulation.

## M093 — Reading-room upper facade and roofline
- Completed the upper civic elevation with three sash-window bays, stone reveals, brass/iron glazing divisions and recessed wall panels.
- Added paired pilasters, layered cornice, dentils, raised parapet coping and roof ventilators.
- Kept the pass visual-only and non-colliding.

## M094 — Roof continuity
- Closed the reading-room front/east roof junction with aligned curbs, coping and a continuous side cornice fascia.
- Added low roof deck, hatch, vent louvers and rainwater hopper/termination details.
- Preserved static, non-colliding construction.

## M095 — Material readability
- Improved reading-room upper and ground-floor glazing depth and material separation.
- Added keystones, sill end-caps, corner quoins and cornice shadow course.
- Kept the pass static and lightweight.


## M096 — Reading-room entrance joinery
- Refined both oak door leaves with layered mouldings, inset panels, kick plates, glazing divisions and period hardware.
- Added a divided glazed transom and dressed threshold transition.
- Kept the existing portal and gameplay wiring unchanged; geometry remains static and non-colliding.


## M097 — East elevation finish
- Improved side-window reveals, lintels and sill support details.
- Completed the plinth transition, corner quoins and rainwater pipe fittings.
- Added upper corner drip blocks and a low stone apron; no gameplay access or collision changes.


## M098 — Reading-room rear elevation
- Completed the north-facing rear wall with aligned plinth, cap, shadow joint and belt course.
- Added three rear sash bays with stone lintels/sills and restrained brass joinery.
- Added a compact service door, rear corner quoins, cornice return and shallow paving apron.
- All additions are static, low-poly and non-colliding; no portal, footprint, route or save-state changes.


## M099 — Rear service court
- Extended the civic square paving language to the reading-room rear elevation with modular stone setts and alternating pale units.
- Added low edge kerbs, a service-door landing, shallow risers and brass nosing.
- Added a wall-side drainage channel, brass grate accents, east-corner splash pad and an outward-facing enamel service plaque.
- All pieces remain static and non-colliding; existing portals, routes, interaction IDs and save data are unchanged.


## M100 — Reading-room corner and roof integration
- Completed the four-corner masonry transition pass, including west elevation quoins and front/rear returns.
- Connected the west and rear roof curb/coping runs and finished the perimeter corner caps.
- Aligned plinth caps, shadow joints and cornice returns across adjacent elevations.


## M101 — Reading-room civic forecourt
- Added a coherent paved approach from Bell Square to the public reading-room entrance.
- Added stone panel joints, border bands, brass threshold marker, drainage grate and flush civic medallion.
- Preserved existing pedestrian access and interaction geometry.


## M102 — Bell Square public-realm finish
- Finished streetlamp bases, bench paving pads and planter coping with coordinated civic stonework.
- Defined the lateral square thresholds and completed the north-edge paving/drainage transition.
- Kept the existing public-space layout and traversal unchanged.


## M103 — Bell Square street-corner transitions
- Added coordinated stone aprons and dressed corner blocks at all four square corners.
- Added south-corner drainage details, flush brass datum studs and southern paving transitions.
- Preserved open pedestrian access and existing world interactions.


## M104 — Bell Square side-street frontage
- Added paired side-street kerb and coping runs with dressed-stone transitions.
- Added linear drainage details, approach landings, end blocks and flush datum plates.
- Preserved the square's pedestrian openings and existing interactions.


## 105 — Bell Square building-to-street transitions
- Added front, side and rear dressed-stone apron panels around the public reading room.
- Added aligned perimeter bands, expansion joints, paving modules, corner stones and a brass entrance threshold detail.
- Kept all new geometry static and non-colliding; existing portals and pedestrian circulation are unchanged.


## 106 — Reading-room facade base material transitions
- Added layered plinth shadow and cap lines, modular masonry joints and corner returns.
- Improved ground-floor display-window spandrels, glazing reveals, highlights and sill hardware.
- Added restrained brass datum details tying the display bays into the civic entrance.


## Campaign expansion — The Town Chronicle
- Expanded the narrative campaign from 3 to 8 chapters and from 12 to 32 objectives.
- Added postal-history, countryside-almanac, goods-ledger, railway-timetable and wildlife-landscape chapters using existing world interactions.
- Added overall chapter/objective progress reporting and versioned campaign save data.
- Migrated completed legacy three-chapter saves forward to Chapter IV, preserving player progress.


## M108 — Save integrity and recovery
- Added schema-versioned, timestamped saves with SHA-256 integrity verification.
- Added staged file replacement and automatic last-known-good backup rotation.
- Added validation before mutating live game state and recovery from a damaged primary save.
- Preserved the recovery backup during restoration and retained compatibility with version-one saves.
- Added automated regression tests for backup rotation, checksum tampering, recovery and legacy loading; wired them into CI.


## M109 — Autosave and story checkpoints
- Added silent autosaves every four minutes during active gameplay.
- Added checkpoint saves after mission and story-chapter completion.
- Added a final checkpoint before quitting from the pause menu.
- Kept autosaves unobtrusive while retaining the existing manual save feedback.


## M110 — Unified Empire Bay Field Journal
- Replaced the compact mission panel with a scrollable field journal covering the main campaign and side activities.
- Added manager summaries for campaign objectives, neighborhood mission, parcel errand, resident relationships/favors, rail freight, depot audit, rural deliveries and retail stock replenishment.
- Added exploration discovery and active waypoint details.
- Refreshes journal data after interactions and progression changes; uses the existing J key binding.
- Added automated field-journal regression tests to CI.


## M111 — Persistent community standing
- Added five persistent reputation ranks and point progression for completed story and neighborhood activities.
- Added a unique activity ledger to prevent repeat awards.
- Connected mission, chapter, errand, social, freight, depot, rural delivery and retail completion events.
- Added rank-up notifications and a Community Standing section to the Field Journal.
- Upgraded save schema to version 3 with profile persistence while retaining legacy save support.
- Added automated rank, deduplication and save/load regression tests.



## M112 — Branching story decisions
- Added three player-authored narrative decisions with two validated options each.
- Added delayed branch-specific callbacks in later Town Chronicle locations.
- Persisted decisions and callback delivery history; the Field Journal tracks pending consequences.
- Added regression coverage and a dedicated Godot CI test gate.


## M113 — Persistent community and ambient consequences
- Connected all six narrative outcomes to named residents and persistent relationship memories.
- Added branch-aware return greetings and unique influence-event tracking.
- Added story-specific ambient town events to the existing activity cycle.
- Reconstructs world consequences after load without repeating relationship awards.
- Added dedicated regression tests and CI validation.


## M114 — Decision-shaped campaign routes
- Connected the three established Chronicle decisions to later campaign research routes in Chapters IV–VI.
- Volunteer versus civic archive credit changes the order and wording of the postal-history research stops.
- Local-grower versus shared-access market priorities changes the order and wording of the countryside-almanac research stops.
- Photograph preservation versus neighborhood sharing changes the order and wording of the goods-ledger research stops.
- The Field Journal and active objective now reflect the selected route; all branches retain the same objective count, chapter rewards and completion path.
- Legacy saves and campaigns without a recorded decision retain a valid default route; story choices remain persisted by the existing consequence save section.
- Added six-branch route, HUD, journal, save reconstruction and fallback regression coverage to Godot CI.


## M115 — Persistent public Chronicle records
- Narrative choices now publish permanent, branch-specific updates at their actual follow-up locations: the Bell Street market noticeboard, public reading-room catalogue and Westfield rural post counter.
- The world-interactable registry updates both first-visit and repeat-visit descriptions, so the chosen public record remains visible even if the player had already inspected the location before making the decision.
- Public records are reconstructed from the existing saved decision data after loading; no duplicate save ledger or migration is required.
- The Field Journal now lists every published public record alongside decision and callback status.
- Added regression coverage for all six outcomes, correct location targeting, unselected/unknown locations, journal visibility and save/load reconstruction.


## M116 — Living community calendar

- Added an eight-event recurring town calendar spanning Bell Square, the Bell Street Reading Room, Northline Market, Westfield Post Office, Willow Lake, Northline Visitor Centre and Pine Hollow Campground.
- Events announce at fixed gameplay intervals through the existing neighborhood HUD without spawning crowds, adding physics bodies or increasing scene rendering cost.
- Added current/next event queries, deterministic event order, catch-up handling for long frames and a Field Journal calendar section.
- Kept calendar state session-scoped; no save migration or duplicate reward path was introduced.
- Added regression coverage for event timing, ordering, location metadata, multi-interval catch-up and journal output.


## M117 — Resident routines and contextual conversations

- Extended the resident day cycle with a fourth community-place phase while retaining home, garden and lane phases.
- Added public gathering destinations for key residential, lakeside, reserve and visitor-centre residents; other schedules safely fall back to their existing lane destination.
- Added one-shot arrival signals so the neighborhood HUD can report residents reaching a shared place without per-frame message spam.
- NPC conversations now receive the actor's world position and can reference nearby authored locations: Bell Square, The Corner Cup, Westfield Green, Willow Lake, Northline Fields, Pine Hollow, Ridgeview and the Woodland Trail.
- Kept old three-argument social dialogue calls compatible and avoided adding crowd entities or persistent save state.
- Added regression tests for the fourth schedule phase, resident arrival deduplication and location-aware dialogue.


## M118 — Active community gatherings
Converted the town calendar into timed live events with authored coordinates, resident attendance, event lifecycle, deterministic gathering positions, countdown and journal reporting. Residents return to their regular routes when an event ends. Added priority ambient notices and automated regression coverage.


## M119 — Resident activity routines
Added activity-specific resident idles, focus-facing movement, contextual routine dialogue, calendar gathering pose overrides and Field Journal routine summaries. Corrected a duplicate resident-arrival signal connection and added automated activity regression tests.


## M120 — Pedestrian social life

- Passing pedestrians now exchange brief friendly greetings with nearby named residents, with facing, timed pauses, temporary social poses and pair cooldowns.
- Added low-cost neighborhood encounter reporting and automated regression coverage.
- Corrected strict GDScript type annotations that blocked story-consequence and main-scene compilation.


## M121 — Signal-aware pedestrian crossings and traffic flow
- Added two named pedestrian routes that traverse the marked Bell Street crossings.
- Pedestrians wait through vehicle green and amber phases and cross only during the red phase.
- Crossing occupancy is exposed to civilian traffic and the town bus so vehicles yield while a pedestrian is on the crossing.
- Added low-cost vehicle following-gap checks to reduce visual bumper overlap on the traffic loop.
- Added signal phase accessors and automated regression coverage for phase rules, crossing permission, pedestrian right-of-way and vehicle spacing.
