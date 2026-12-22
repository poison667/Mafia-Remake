# Development Status

## Milestone 001 — Foundation scaffold

- Created a clean Godot 4 project structure.
- Configured the Compatibility renderer for modest hardware.
- Added a procedural blockout district with collision-enabled buildings.
- Added a third-person CharacterBody3D controller with mouse-look, walking, sprinting, and gravity.

## Milestone 002 — NPC interaction and dialogue

- Added reusable NPC script with character names, individual greetings, and repeat-conversation responses.
- Spawned Nico Bellini, Rosa Moretti, and Eddie Walsh.
- Added player camera-ray interaction on E and an on-screen dialogue panel.

## Milestone 003 — Mission framework and first objective chain

- Added a mission manager with explicit not-started, active, and completed states.
- Added "A Favor for the Neighborhood": speak with Nico, inspect the community noticeboard, return to Nico.
- Added a J-key journal panel and implemented the Space jump input.

## Milestone 004 — Vehicle traversal prototype

- Added a reusable sedan controller using CharacterBody3D for modest-hardware compatibility.
- Added enter/exit interaction using E, with player visibility, collision, input, and camera handoff.
- Added forward/reverse acceleration, steering, passive coasting, and Space braking.
- Added a parked vehicle to the initial street blockout.
- Vehicle physics are intentionally arcade-style and do not simulate real-world driving.

## Milestone 005 — Enterable interior and persistence

- Added a reusable E-key interior portal that transfers the player between the street and a diner interior.
- Built a compact diner room from collision-enabled procedural geometry and simple furniture props.
- Added a JSON save manager using Godot's `user://` storage.
- F5 stores player position/rotation and mission state, objective progress, completion count, and cash.
- F9 validates and restores saved player and mission data; malformed or missing saves return a HUD message.

## Milestone 006 — Streetscape and visual atmosphere

- Added an asphalt road surface, dashed center markings, and two sidewalk strips.
- Added a paved approach at the diner entrance, four street lamps, and two low-cost bench props.
- Added a separate ambience controller with procedural dusk sky, sky-based ambient light, filmic tonemapping, and subtle distance fog.
- Kept the Compatibility renderer and avoided real-time lamp shadows to limit rendering cost.

## Milestone 026 — Northline countryside settlement

- Added a rural road branching from the western approach of Main Avenue and connecting to a small countryside hamlet.
- Added a farmhouse, general store, barn, old stone well, cultivated field plot, roadside trees, timber fencing, and rural signage/interactions.
- Added Mabel Carter and Elias Ford as local residents with contextual dialogue.
- Added an enterable, furnished farmhouse interior with a kitchen-note interaction and return portal.
- Reused the existing procedural building, room, NPC, world-interactable, and interior-portal systems; no external assets or new dependencies.
- Kept decorative trees and fence meshes visual-only to avoid unnecessary physics overhead.
- GitHub source read-back completed; Godot parser/runtime validation remains pending.

## Milestone 027 — Northline farmland and orchard

- Expanded the ground plane and collision footprint to 280 × 280 units for the additional countryside.
- Added an eastbound rural farm track branching behind Northline Hamlet, with roadside shoulders, markings, and lamps.
- Added two cultivated field plots with visible crop rows, a small orchard, and a farm packing shed.
- Added inspection points for the crop fields, orchard, packing shed, and farm-track sign.
- Added Graham Pike and Iris Bell as local farm and orchard residents.
- Reused existing rural tree/fence, building, NPC, and world-interactable helpers; no external assets or heavy simulation.
- GitHub source read-back completed; Godot parser/runtime validation remains pending.

## Validation

- GitHub source files are read back after commits.
- Static review completed for file paths, signal wiring, and configured input actions.
- Godot editor/parser/runtime validation remains pending because a Godot executable is not available in this environment.

## Milestone 007 — Pedestrian routines and district activity

- Added a reusable pedestrian controller with waypoint-loop movement, brief pauses, facing direction, and E-key conversations.
- Spawned four named residents across both sidewalks with distinct clothing colors and offset walking lanes.
- Kept pedestrians on the sidewalk strips and connected their dialogue to the existing interaction HUD.
- Used simple capsule/sphere meshes and lightweight CharacterBody3D movement; no navigation server, skeletal animation, or real-time shadows were added.
- Pedestrian dialogue IDs are ignored by the current mission objective logic, so ambient conversations do not advance or reset the active mission.


## Milestone 008 — District expansion and local interactions

- Added a second east-west street with sidewalks and a short connector to the original avenue.
- Added three distinct storefronts: Bell Street Grocery, Northline Books, and Ward & Sons Tailor.
- Added the Bell Street clock landmark as a recognizable district meeting point.
- Added a reusable world-interactable script with collision, an interaction marker, first-visit text, and repeat dialogue.
- Connected storefront and landmark interactions to the existing dialogue HUD and mission interaction signal.
- Kept new geometry procedural and avoided navigation meshes, skeletal animation, and additional shadow-casting lights.

## Milestone 009 — Shop interiors and local service systems

- Added separate walkable interiors for Bell Street Grocery, Northline Books, and Ward & Sons Tailor, connected through E-key portals.
- Added simple shelves, counters, item displays, and shop signage using low-cost procedural geometry.
- Added one distinct purchasable neighborhood item per shop: bread ($5), a district guidebook ($8), and a wool overcoat ($15).
- Added a reusable shop manager that checks available cash, prevents duplicate purchases, deducts the price, and tracks owned items.
- Extended F5/F9 persistence to include shop inventory while retaining compatibility with older saves that do not contain shop data.
- Godot parser/runtime validation remains pending.


## Milestone 010 — Living neighborhood economy

- Added a wallet HUD that refreshes whenever the shared cash balance changes.
- Added an I-key inventory panel that displays purchased item names and descriptions are retained in the inventory records.
- Added a lightweight shopkeeper character to each shop interior, with first and repeat dialogue.
- Added a one-time neighborhood parcel errand: speak with Rosa, collect the parcel, and deliver it to Eddie at the diner for a $12 reward.
- Added persistent errand state to F5/F9 saves; older save files default to an available errand.
- Kept the activity non-combat and the new characters built from low-cost primitive meshes.
- Godot parser/runtime validation remains pending.


## Milestone 011 — Residential district and enterable homes

- Extended the ground plane and collision footprint to 150 × 150 units.
- Added a residential lane north of the Bell Street storefronts, with asphalt, sidewalks, dashed markings, and three low-cost street lamps.
- Added three distinct residential exteriors: Miller House, Parker Apartments, and Holloway Flats, each with windows, trim, nameplate, and an inspectable mailbox.
- Added E-key entry portals and separate furnished interiors for all three buildings, with return portals to the residential lane.
- Furnished each interior with simple collision-enabled furniture props and a local inspection interaction.
- Reused the existing portal and room-building systems; no new heavy rendering or navigation dependencies.
- Godot parser/runtime validation remains pending.


## Milestone 012 — Residential life and neighborhood characters

- Added Arthur Miller, June Parker, and Helen Brooks inside their respective homes, each with original first-visit and repeat dialogue through the existing NPC framework.
- Added Walter Price as the residential lane caretaker, with dialogue introducing the shared neighborhood space.
- Added a small community garden and bench area with an inspectable interaction.
- Kept the additions on the existing lightweight NPC, interaction, and procedural-geometry systems; no navigation meshes or new dependencies.
- Godot parser/runtime validation remains pending.


## Milestone 013 — Resident daily schedules

- Added a reusable resident schedule controller with a 240-second in-game cycle split into three 80-second phases.
- Arthur, June, and Helen rotate between their home interiors, the shared garden, and the residential lane; caretaker Walter also moves between his post and the shared spaces.
- Added a compact HUD status label that reports the current neighborhood phase.
- The controller updates on a low-frequency interval and uses simple position movement; no navigation server, pathfinding, or new dependencies.
- Godot parser/runtime validation remains pending.


## Milestone 014 — Neighborhood relationships and social favors

- Added a reusable social manager tracking first conversations and relationship scores for Arthur, June, Helen, and Walter.
- Added relationship tiers (New face, Friendly, Neighborly, Trusted) and an R-key neighborhood relationships panel.
- Added Walter's one-time garden-care favor: accept the request, read the garden notice, and report back to Walter.
- Repeated conversations do not farm relationship points; first meetings and the completed favor are unique progress events.
- Extended F5/F9 persistence with relationship scores, met-resident records, and favor state. Older saves without social data remain supported.
- Kept the system non-combat, data-light, and compatible with the existing HUD and interaction framework.
- Godot parser/runtime validation remains pending.


## Milestone 015 — Personal favors, memories, and relationship consequences

- Expanded the social manager with one distinct, non-combat favor for each residential character: Arthur's mailbox note, June's apartment noticeboard, Helen's seedling inspection, and Walter's garden-care notice.
- Each favor has a clear offer, inspection, and report-back progression; completion is one-time and grants relationship progress.
- Added per-character shared-memory records for first meetings and completed favors.
- NPC dialogue now reflects favor progress, completed help, and higher trust tiers rather than repeating a generic greeting.
- Expanded the R-key panel to show each resident's relationship, latest shared memory, and current favor objective.
- F5/F9 now persist memories and all four favor states. Existing Milestone 014 Walter favor saves are migrated into the new state structure; older saves remain supported.
- Godot parser/runtime validation remains pending.


## Milestone 016 — Living neighborhood activity

- Added a lightweight world activity manager that emits phase-aware neighborhood updates and ambient events on a 48-second interval.
- Added resident social moments that correspond to the existing shared garden and residential-lane schedule, without awarding automatic relationship points or interrupting player conversations.
- Added storefront status signs that reflect the residents' current routine: daily preparation, neighborhood opening hours, and late shopping.
- Added a compact HUD activity line so the district communicates changes without flooding the dialogue panel.
- Kept activity updates timer-driven and data-light; no navigation, animation rigs, or additional rendering dependencies.
- Godot parser/runtime validation remains pending.


## Milestone 017 — Public square and reading room

- Added a paved civic square with benches, street lamps, and a public notice case.
- Added the Bell Street Public Reading Room exterior and an E-key entrance/return portal.
- Built a walkable interior with reading tables, bookcases, a catalogue interaction, and a community book exchange.
- Kept the public space on existing portal, interaction, and procedural-geometry systems; no new dependencies.
- Godot parser/runtime validation remains pending.


## Milestone 018 — Town café and public life

- Added The Corner Cup café exterior on the east side of the civic square, with a paved pedestrian connection and storefront signage.
- Added an E-key entrance and return portal for a furnished café interior.
- Built a counter, display case, tables, chairs, menu interaction, and community calendar using existing procedural geometry helpers.
- Added three civilian characters: Clara Bennett, Samuel Price, and café proprietor Miriam Cole, each with individual dialogue.
- Reused existing NPC, world-interactable, and interior-portal systems; no new dependencies or heavyweight assets.
- Godot parser/runtime validation remains pending.


## Milestone 019 — Civic office and town routines

- Added the Bell Street Post & Civic Office on the north-east side of the public district, with a paved pedestrian connection and storefront signage.
- Added an E-key entrance/exit and a walkable civic interior with service counter, sorting shelves, waiting area, and public information board.
- Added an exterior post box and interactions for civic service information and mail sorting.
- Added Evelyn Ward as the civic clerk, Thomas Gray as a neighborhood courier, and Ada Finch as a local news vendor.
- Added lightweight three-phase movement routines for the courier and news vendor using the existing resident schedule manager.
- Reused existing procedural geometry, NPC, and portal systems; no new dependencies.
- Godot parser/runtime validation remains pending.


## Milestone 020 — Bell Street Market

- Added a paved open-air market area along the Bell Street commercial frontage, with pedestrian approaches, benches, and street lighting.
- Added three covered market stalls: seasonal produce, flowers and garden supplies, and household goods.
- Added contextual E-key browsing interactions for each stall and a public market noticeboard with delivery and market-day information.
- Added three stallholders: George Bell, Lydia Hart, and Frank Doyle.
- Added two additional civilian pedestrians with looping routes around the market perimeter to increase visible foot traffic without pathfinding overhead.
- Reused existing procedural geometry, pedestrian, NPC, and world-interactable systems; no new dependencies or heavy assets.
- Godot parser/runtime validation remains pending.


## Milestone 021 — Bell Street Loop transit

- Added four marked bus stops: Main Avenue, Market Square, Northline Street, and West Connector.
- Added a low-poly town bus that continuously follows a closed loop across the original avenue, west connector, and secondary commercial street.
- Added timed dwell periods at each stop, with route status and departure updates displayed in the HUD.
- Added E-key route-information interactions at all four shelters.
- Kept the bus non-colliding and implemented it as a lightweight Node3D route controller; no navigation server, vehicle physics, or external assets required.
- Godot parser/runtime validation remains pending.


## Milestone 022 — Town traffic

- Added four distinct low-poly civilian cars in muted period-appropriate colors.
- Added a continuous traffic loop following the main avenue, east and west connectors, and secondary commercial street.
- Vehicles turn at route corners and circulate independently of the Bell Street Loop bus.
- Added a dedicated traffic-status HUD line.
- Cars are visual-only Node3D actors without collision or physics simulation to preserve performance.
- Godot parser/runtime validation remains pending.


## Milestone 023 — Junctions and pedestrian crossings

- Added synchronized traffic signal units at three key junction locations, with visible red, amber, and green lamps.
- Added a timed signal cycle and a shared vehicle-proceed state.
- Updated ambient traffic so cars hold at controlled route points during amber and red phases and resume on green.
- Added marked pedestrian crossings at the avenue, secondary street, and connector intersections.
- Added a HUD line reporting the current signal phase.
- Reused procedural meshes and the existing lightweight traffic controller; no external assets or physics-heavy systems.
- Godot parser/runtime validation remains pending.


## Milestone 024 — Parking areas and roadside details

- Added three off-street parking bays serving the civic district, Bell Street Market, and residential lane.
- Added painted parking stall dividers, perimeter markings, and clearly visible parking signs.
- Added five parked civilian vehicles in distinct colors, including one marked taxi.
- Added street bins, a newspaper box, planters, and a short row of pedestrian bollards around public spaces.
- Added a reusable parked-vehicle visual script. Parked cars have no collision, physics body, or per-frame processing.
- Kept the additions procedural and compatible with the lightweight Compatibility-renderer approach.
- GitHub source read-back completed; Godot parser/runtime validation remains pending.


## Milestone 025 — Northline Service station

- Extended Main Avenue westward and added a short access road to a new roadside service forecourt.
- Added the Northline Service office and separate workshop frontage with period-style signage.
- Added a forecourt canopy and two decorative fuel pumps with E-key inspection interactions.
- Added a service-hours board and workshop entrance information interaction.
- Added an enterable, furnished service office with a counter and maintenance records.
- Added mechanic Leon Mercer with contextual dialogue.
- Reused existing building, portal, NPC, and world-interactable helpers; no external assets or physics-heavy systems.
- GitHub source read-back completed; Godot parser/runtime validation remains pending.


## Milestone 028 — Countryside life and produce collection

- Added a short rural lane spur and a marked produce collection yard connected directly to the Northline farm track.
- Built a sorting/loading area with a weighing table, stacked produce crates, and a contextual delivery-board interaction describing the next Bell Street Market collection.
- Added independent daily routines for Graham Pike and Iris Bell, moving between their rural home positions, shared work areas, and orchard-side paths.
- Reused the existing resident schedule controller and procedural geometry helpers; crates remain visual-only and the yard adds no physics-heavy systems.
- Godot parser/runtime validation remains pending.


## Milestone 029 — Willow Run riverside route

- Added Willow Run as a visual countryside waterway alongside the eastern fields.
- Raised the farm-track crossing into a timber-deck bridge with stone supports and simple edge detailing.
- Added a riverside footpath, Willow Bend rest stop, bench, trees, and route waymarker.
- Added contextual interactions for the bridge, waterway, and rest stop.
- Reused existing procedural surface, prop, building, and interaction helpers; the waterway and footpath remain lightweight visual geometry.
- Godot parser/runtime validation remains pending.


## Milestone 030 — Willow Lake lakeside settlement

- Added Willow Lake as a distinct countryside destination west of the farm fields, within the existing world footprint.
- Connected the lakeshore to Northline Hamlet with a compact rural access lane, path edging, fencing, and roadside trees.
- Added a lakeside cabin and fishing hut with contextual inspection interactions.
- Built a timber dock with support posts, plank detailing, and a tied visual-only rowboat.
- Added a scenic overlook, bench, route information board, and shoreline landmarks.
- Added Caleb Turner and Nora Whitaker with individual dialogue and lightweight home/shore/route routines using the existing resident schedule controller.
- Reused existing procedural geometry, NPC, interaction, and schedule systems; no new dependencies or physics-heavy systems.
- GitHub source read-back is checked after commits; Godot parser/runtime validation remains pending.


## Milestone 031 — Northline woodland trail

- Added a woodland access lane branching west from Northline Hamlet and a marked footpath through a compact forest area.
- Built a ranger cabin, forest clearing, resting bench, route markers, fencing, and low-cost tree cover.
- Added contextual inspection interactions for the ranger cabin, woodland trail, clearing, and route marker.
- Added Martin Hale and Sylvia Reed with individual dialogue and lightweight cabin/clearing/trail routines.
- Reused existing procedural geometry, NPC, world-interactable, and resident-schedule systems; no new dependencies or physics-heavy systems.
- GitHub source read-back is checked after commits; Godot parser/runtime validation remains pending.


## Milestone 032 — Ridgeview Lodge and mountain road

- Added a winding gravel mountain road climbing through the western countryside to a hilltop plateau.
- Added hillside trees, roadside fencing, lighting, and a mountain route information point.
- Built Ridgeview Lodge with a veranda, visitor notice, and a hilltop valley lookout with benches.
- Added contextual interactions for the mountain road, lookout, lodge notice, and veranda.
- Added Eleanor Finch and Daniel Cross with individual dialogue and lightweight lodge/overlook routines.
- Reused existing procedural geometry, NPC, world-interactable, and resident-schedule systems; no new dependencies or physics-heavy systems.
- GitHub source read-back is checked after commits; Godot parser/runtime validation remains pending.


## Milestone 033 — Bell Street East railway

- Added a northern railway corridor with low-poly rails, sleepers, and a compact loop route.
- Built Bell Street East station with a platform, canopy, waiting benches, station building, and pedestrian access path.
- Added passenger timetable, station, and railway access interactions.
- Added a lightweight visual-only passenger train with waypoint movement, a station dwell, and HUD arrival/departure announcements.
- Added Harold Bennett and Lily Morgan with dialogue and lightweight station-area routines.
- Added `scripts/passenger_train.gd`; no physics-heavy train simulation or external dependencies.
- GitHub source read-back is checked after commits; Godot parser/runtime validation remains pending.


## Milestone 034 — Northline Fields station and freight yard

- Extended the eastern railway corridor south into the Northline farm district.
- Added Northline Fields rural passenger platform, shelter, benches, station access path, and timetable interactions.
- Added a freight yard with a loading apron, goods shed, supply stacks, and stationary visual freight wagon.
- Added inspection interactions for the station, timetable, farm access path, freight yard, goods shed, and freight wagon.
- Added Ruth Calder and Owen Price with dialogue and lightweight station/yard routines.
- Reused the existing railway geometry helper, NPC, world-interactable, and resident-schedule systems.
- GitHub source read-back is checked after commits; Godot parser/runtime validation remains pending.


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

- Added a dedicated road-goods depot with covered receiving apron, three marked storage bays, depot signage, and a visual-only delivery truck.
- Connected the depot by service roads to the farm track and Northline Fields station approach.
- Added depot clerk Martha Cole and delivery driver Henry Vale with lightweight routines.
- Added a persistent four-step stock audit with a one-time $15 reward.
- Extended freight-manager save data; existing saves default to an available depot audit.
- Godot parser/runtime validation remains pending.


## Milestone 038 — Northline rural delivery loop

- Added a signed delivery loop linking the goods depot, farm produce collection yard, Northline Hamlet, and farm track.
- Added a marked turnout at the produce collection yard and a hamlet delivery stop.
- Added Beatrice Lane and Arthur Webb with lightweight daily routines.
- Added a persistent route task with two delivery checks and an $18 one-time completion reward.
- Extended freight-manager save data with backward-compatible route progress.
- Godot parser/runtime validation remains pending.


## Milestone 039 — Northline countryside visitor centre

- Added a signed access spur from the farm track, visitor parking, and an accessible entrance approach.
- Built an enterable regional visitor centre with reception desk, waiting benches, wall map, and countryside guide brochures.
- Added route information for the hamlet, farms, Willow Run, Willow Lake, woodland trail, Ridgeview Lodge, and both passenger stations.
- Added public visitor facilities, a sheltered picnic area, drinking fountain, and bicycle stands.
- Added Grace Holloway and Peter Lang with lightweight schedule-driven routines.
- Reused existing geometry, portal, interaction, NPC, and schedule systems; no new external dependencies.
- Godot parser/runtime validation remains pending.


## Milestone 040 — Willow Lake recreation and nature loop

- Extended the Willow Lake public walking network with a marked west-bank route and north-shore connection.
- Added a birdwatching shelter, nature interpretation board, wooden route markers, benches, and path lighting.
- Added a small recreation green with picnic seating and a route-loop information interaction.
- Added Olivia Marsh and George Ellis with lightweight daily routines.
- Reused existing procedural geometry, interaction, NPC, and schedule systems; no new external dependencies.
- Godot parser/runtime validation remains pending.


## Milestone 041 — Ridgeview Meadow Wildlife Reserve

- Added a signed countryside footpath branching from the existing mountain road to a protected meadow and pond habitat.
- Added a marked nature loop, raised observation deck, screened wildlife hide, habitat information point, and community wildlife survey board.
- Added lightweight static bird visuals, woodland-edge trees, meadow ground, benches, and path lighting.
- Added Elise Porter and Ben Carter with schedule-driven reserve and nature-walk routines.
- Reused existing procedural geometry, world interactions, NPCs, and resident schedules; no new external dependencies.
- Godot parser/runtime validation remains pending.


## Milestone 042 — Pine Hollow Campground

- Added a compact campground on the western countryside edge, connected to the Ridgeview Lodge approach by a signed access road.
- Added reception, two rental cabins, three tent pitches, covered communal shelter, wash block, shared fire circle, and visitor amenities.
- Added a marked walking connection toward the Ridgeview countryside paths.
- Added Mara Ellis and Simon Reed with schedule-driven routines.
- Reused existing procedural geometry, world interactions, NPCs, and resident schedules; no new external dependencies.
- Godot parser/runtime validation remains pending.


## Milestone 043 — Northline Countryside Road Network

- Added a 4.8-unit-wide rural connector from the Pine Hollow access lane to the southern entrance of Ridgeview Meadow Wildlife Reserve.
- Documented and signed the continuous countryside route graph linking Northline Hamlet, the lower mountain-road junction, Ridgeview Lodge, Pine Hollow Campground, and the wildlife reserve.
- Added directional marker boards, four route information interactions, reflective bend markers, roadside lighting, and trees.
- Reused existing procedural surface, prop, interaction, and landscaping helpers; no new external dependencies.
- Godot parser/runtime validation remains pending.

## Milestone 044 — Westfield countryside homesteads

- Added Westfield Lane as a new residential branch from the existing lower mountain-road approach.
- Added three separated family properties: Ashcroft Farm, Meadowgate House, and Brookside Farm.
- Each plot contains a farmhouse, a separate barn/outbuilding, a vegetable garden, low timber boundaries, mailbox, and named property frontage.
- Added Clara Ashcroft, Thomas Meadow, and Ruth Brook with the existing three-phase resident schedule controller.
- Added property mailbox, garden, outbuilding, and route-board interactions.
- No ground-plane expansion or new external dependencies; Godot parser/runtime validation remains pending.

## Milestone 045 — Westfield community and rural services

- Added an enterable schoolhouse and classroom, including a timetable, reading noticeboard, and classroom furniture.
- Added an enterable community hall and meeting room with a public register and meeting furniture.
- Added a covered rural post point with separate mail sorting and parcel collection interactions.
- Added Westfield Community Green and a marked pedestrian spine connecting Westfield Lane to the school, hall, post point, and two additional cottages.
- Added Ellis Cottage and Finch Cottage with two household residents.
- Added schoolteacher Edith Palmer, hallkeeper Robert Hayes, and post clerk Nell Carter.
- All five new civilians use the existing three-phase resident schedule system. No map expansion or new external dependency.
- Godot parser/runtime validation remains pending.

## Milestone 046 — Northline Rural Link

- Added the Northline Rural Link, a second autonomous visual-only bus route.
- Connected Bell Street West, Northline Hamlet, Lower Mountain Junction, and Westfield North/Central/South.
- Added six covered stops, route information interactions, and a regional route board.
- Added a short pedestrian path from the Northline Hamlet stop toward the settlement lane.
- Extended `scripts/town_bus.gd` with a configurable route display name; the original Bell Street Loop retains its existing default name.
- Route uses existing road geometry and does not introduce vehicle physics or navigation meshes.
- World footprint remains 280 × 280. Godot parser/runtime validation remains pending.



## Milestone 047 — Northline town expansion

- Added a connected Northline town grid south of the original hamlet, including a new 8-unit-wide commercial street and links to the existing farm track and visitor-centre access.
- Built Northline Town Square with benches, lamps, a public notice case, drinking fountain, and regional transport information.
- Added three enterable businesses—Northline Bakery, Northline Café, and Northline Hardware—with local shop counters and purchasable items.
- Added an enterable Town Hall with a public meeting register and a separate public convenience block.
- Added five civilians with three-phase home/square/street routines and two lightweight pedestrian loops.
- Extended the Northline Rural Link through the town centre with a new Town Square stop; the original Bell Street Loop is unchanged.
- World footprint remains 280 × 280 units. No new manager, external dependency, navigation mesh, or physics-heavy vehicle system.
- GitHub source readback completed; Godot parser/runtime validation remains pending.


## Milestone 048 — Northline residential quarter

- Added a residential street (90 × 7 units) with a 6 × 24-unit access spur to the existing farm track.
- Added four enterable homes: Oakfield House, Maple Row House, Cedar Cottage, and Linden House. Each has a separate interior, entrance/exit portal, mailbox, kitchen garden, and low-cost landscaping.
- Added a shared residential green, neighbourhood noticeboard, and mail kiosk.
- Added Daniel Oak, Clara Maple, Peter Cedar, and Martha Linden with existing three-phase home/garden/lane routines.
- Added two lightweight pedestrian loops and a marked path connecting the quarter to Northline Town Square.
- World footprint remains 280 × 280; interiors use a separate underground Y layer within the existing map's X/Z bounds. No new external dependencies or manager.
- GitHub source readback completed; Godot parser/runtime validation remains pending.


## Milestone 049 — Northline commercial and industrial district

- Expanded the ground plane and floor collision from 280 × 280 to 360 × 360 units; the new X/Z bounds are -180 to +180.
- Added the northern commercial avenue (140 × 8 units, centre X=68/Z=145), a 6 × 20-unit access connector at X=-4, and a 7 × 18-unit loading spur at X=96.
- Added Northline Supermarket (20 × 12 exterior footprint) with a larger walkable interior, four aisle fixtures, staffed counter, and a one-time purchasable grocery basket.
- Added Northline Pharmacy and Northline Home Stores as enterable businesses with shop counters and household stock.
- Added customer parking (18 × 16), Northline Trade Warehouse (22 × 14), covered loading apron, three marked stock pallets/bays, and a fenced 22 × 20 service yard.
- Added an enterable warehouse office on a separate Y=-108 interior layer; the Northline retail interiors use Y=-90.
- Added a 7-unit-wide perimeter road at X=148 between Z=95 and Z=145, joining the commercial avenue to the existing farm track and the original goods-depot access route.
- Added Helen Morris, David Mercer, Grace Nolan, Victor Hayes, and Patrick Cole with three-phase routines, plus two pedestrian loops.
- Reused existing shop manager, counter, portal, NPC, schedule, surface, and interaction systems. No new external dependency, navigation mesh, or physics-heavy vehicle simulation.
- GitHub source readback completed; Godot parser/runtime validation remains pending.


## Milestone 050 — Northline commercial logistics

- Added `RetailLogisticsManager` with a five-stage replenishment workflow: manifest, loading check, supermarket receiving, pharmacy/home-store receiving, and sign-off with Victor Hayes.
- Added three stock ledgers. Purchases through the corresponding shop counters decrement the correct store stock; a completed delivery replenishes all three stores to 100%.
- Added a low-poly visual-only delivery van on a continuous route linking the trade warehouse, commercial avenue, perimeter road, farm track, and Northline Goods Depot junction.
- Added four dispatch/receiving interactions and a dedicated retail logistics HUD status line.
- Extended F5/F9 save data with backward-compatible delivery progress, stock levels, and last logistics status.
- No external dependencies, physics vehicles, or navigation meshes. Godot parser/runtime validation remains pending.


## Visual Foundation 001 — Character presentation and production direction

- Added reusable `scripts/character_visual.gd`, a lightweight humanoid appearance made from low-cost meshes.
- Replaced the player capsule render while retaining the collision capsule, camera, movement, interaction, and save behavior.
- Updated stationary NPCs and pedestrians to use the shared appearance component; pedestrians and the player get a simple velocity-driven limb swing.
- Reworked the HUD into one compact, translucent status panel rather than a long stack of unframed labels.
- Upgraded the shared building helper with varied muted wall colors, framed front windows, stone base trim, entry doors, and cornices; Bell Street's north-side buildings now face the avenue.
- Reviewed free assembled map candidates. None is a direct match for the mid-century setting; the current 360 × 360 world geography remains canonical while its art kit is upgraded.
- Added a Godot 4.8 headless validation workflow to GitHub Actions so future commits can be checked by an actual engine runner.
- Source readback completed. The new CI workflow has not yet reported a run, and the current visual changes still require a fresh Godot launch on the user's machine.


## Integrated Visual Production Pass — all five tracks

- **Period architecture:** reusable building façades now include varied muted masonry, stone base trim, framed windows, vertical piers and roof parapets/cornices. Bell Street storefronts gain striped awnings, pedestrian approaches, enamel street signs and period street furniture.
- **Characters:** shared humanoid appearance receives shirt, tie, lapel, eye and pocket detail; existing velocity-driven gait is stronger and remains lightweight. Player movement uses acceleration/friction tuning.
- **Bell Street:** added curb definition, zebra crossing, hydrants, bins, planters, storefront canopy detail, diner booths/menu/warm lighting, and shop shelving/lighting.
- **Vehicles/camera:** sedan gains hood/trunk separation, chrome bumpers/grille, headlights, tail lamps, running boards, door handles, mirrors and roof; driving camera is refined. Player third-person camera uses a collision-aware spring arm and dynamic FOV; vehicle camera handoff searches the nested camera correctly.
- **Quality standard:** added `docs/QUALITY_STANDARD.md` with acceptance criteria for architecture, characters, Bell Street, vehicles/camera, technical performance and regression checks.
- **Production policy:** the existing 360 × 360 world and rural/Northline content remain intact, but geographic expansion is paused until Bell Street passes visual/navigation/interaction/performance review.
- **Validation:** source updates are committed. Godot 4.8 GitHub Actions headless validation must complete successfully before this pass is considered engine-checked; a headless pass does not replace visual testing on the target Intel HD PC.

## Milestone 051 — Gameplay usability and vehicle feedback

Implemented in source:
- Sprint stamina drains while moving at sprint speed and regenerates when not sprinting.
- C toggles a lower movement profile and adjusts player capsule/camera height.
- V swaps the third-person camera shoulder; mouse wheel adjusts camera distance.
- A short camera ray scan displays an E interaction prompt when a talkable target is under the reticle.
- Escape opens a pause menu with resume, save, load, and quit actions.
- HUD clock advances at a controlled in-game rate and shows player X/Z coordinates.
- Vehicle HUD reports speed and headlight state; L toggles two forward spotlights and H plays a generated horn tone.
- No map expansion or new external assets/dependencies were added.

Local visual checks remain necessary for pause-menu mouse interaction, crouch clearance in interiors, prompt visibility, and horn/headlight presentation. Source integration is not proof of visual correctness.

## Milestone 052 — Regional map and navigation

Implemented in source:
- M opens a regional coordinate map; M or Escape closes it.
- Map plots twelve destinations using the current -180..+180 X/Z world bounds.
- Live player marker and selected-destination route line are drawn on the map.
- Destination buttons set a waypoint; a non-colliding 3D beacon marks the destination in the world.
- Navigation status reports straight-line distance, compass bearing, and destination coordinates.
- Current region is detected from player position; visited regions are tracked.
- Waypoint and discovered-region data are saved and loaded through the existing save manager.
- Older save files without navigation data remain supported.

Visual testing is still required for map readability at 1280×720, destination label overlap, and waypoint visibility from the full range of terrain elevations.

## Milestone 053 — The Bell Street Archive

Implemented in source:
- Added `scripts/chapter_manager.gd` with three linked narrative chapters and twelve ordered interaction objectives.
- Added Ida Mercer as the archive editor near Bell Street Civic Square.
- Added printing press display, archive photograph case, and editor's board interactions.
- Reuses existing George Bell, market noticeboard, Evelyn Ward, civic service board, and reading room catalogue.
- Chapter completion awards $18, $22, and $30 once each.
- Added a dedicated story-progress HUD line and deferred chapter dialogue messages.
- Chapter index, objective index, completion count, and final completion state persist in F5/F9 saves.
- Older saves without chapter data remain compatible and start the archive story at its first chapter.

Godot headless import/parse and main-scene launch validation is pending for this commit.

## Milestone 054 — Character Presentation & Social Recognition

Implemented in source:
1. Period-inspired fedora, flat-cap, bowler, and bare-head variants.
2. More complete jacket construction with lapels, hem, buttons, tie, pocket, and brass details.
3. Deterministic character-specific wardrobe/accessory assignment.
4. Visible crouch pose synchronized with the player's crouch state.
5. Speed-responsive walk/run limb cadence.
6. Subtle idle breathing and eased return to neutral pose.
7. Named NPCs turn toward the player at close range with throttled scanning.
8. Pedestrians receive stable wardrobe variants and face their next route segment at pauses.
9. Social recognition now covers 53 named characters, not only the four residential favor characters.
10. First meetings, repeat familiarity, and short shared-memory notes persist through the save system.

Existing resident favor progression and relationship scoring are retained. This milestone changes procedural character presentation and social bookkeeping; it does not claim motion-captured animation or a fully authored facial rig. Godot validation is pending for this commit.


## Milestone 055 — Vehicle and interior presentation pass

Implemented in source:
1. Open-frame sedan cabin with separate dark glazing and period roof/pillar structure.
2. Visible dashboard, front/rear bench seats, steering column and steering wheel.
3. Collision-aware chase camera using a SpringArm3D rig.
4. Independent mouse look while driving; the mouse no longer directly steers the car.
5. Mouse-wheel chase-distance adjustment while driving.
6. Subtle camera lead toward the steering direction.
7. Rolling wheel meshes driven by vehicle speed.
8. Brake lamps illuminate while the service brake is held.
9. Reverse lamps illuminate while reversing.
10. Reusable period interior finish details: floor rugs, timber skirting, ceiling cornices and rosettes in the diner, three original shops, reading room, café and civic office.
11. Portal doors gain inset panels, brass handles and kick plates.

The map remains 360 × 360 units (X/Z −180..+180). This milestone changes presentation only; it does not expand geography or alter save data. GitHub Actions Godot 4.8 headless import/parser and main-scene launch checks are the automated validation gate; in-editor visual and low-end performance review remains required.


## Milestone 056 — Bell Street architectural finish

Implemented as a focused visual-quality bundle:
1. Continuous stone base course on the three original Bell Street shopfronts.
2. Paired vertical pilasters with brass cap details.
3. Recessed-looking display-window surrounds and sill/header courses.
4. Brass vertical and horizontal window mullions.
5. Alternating fabric awning valance panels matched to each shop's trim palette.
6. Simple iron-look awning support brackets.
7. Timber-backed storefront sign panels with brass upper/lower rails.
8. Paired wall lantern props using emissive glass (no extra OmniLights).
9. Low planters framing shopfronts without blocking the entrance line.
10. Market stall cloth valances, canopy corner edging, crate displays and counter skirting.
11. Civic square paving joints, perimeter bands, additional planters and a reading-room wall lantern.

The Bell Street Main Avenue, three-shop frontage, market and civic square are still within the existing map footprint. No new geographic expansion or save migration was introduced. The source uses the existing procedural MeshInstance3D/BoxMesh facade helpers and Compatibility renderer.

## Milestone 057 — Bell Street streetscape quality pass

Implemented a ten-part street-level finish bundle:
1. Continuous kerb runs on Main Avenue and Northline Street.
2. Matching kerbs on the west and east connectors.
3. Narrow drainage channels along the carriageway edges.
4. Modular sidewalk paving-joint grid.
5. Crossing landing pads and low-profile curb-ramp visual treatments.
6. Storm-drain grates with visible slots.
7. Three circular manhole covers placed outside the main wheel paths.
8. Enamel street-name panels on period-style posts.
9. A compact Bell Street Loop bus shelter with bench and route board.
10. Coordinated benches, bins, newspaper box, planters, lamps and parking/loading markings.

The new streetscape meshes are visual-only and do not add collision bodies, lights, navigation meshes or save fields. The map remains 360 × 360 units (X/Z −180..+180). Automated Godot 4.8 import/parser and headless scene launch checks are required; target-machine visual clearance and frame-rate review remain outstanding.

## Milestone 058 — Interior architecture and finish standard

A reusable procedural interior kit is now applied to the established Bell Street public interiors and shops, plus residential apartments and selected Northline/Westfield rooms. The kit adds: (1) timber skirting, (2) upper picture rails, (3) lower wall panelling, (4) shallow ceiling cross-beams, (5) three framed local prints, (6) a low radiator with repeated fins, (7) a warm emissive pendant, (8) a perimeter floor border, (9) consistent material treatment through the shared facade material helper, and (10) non-colliding decorative construction separate from existing room collision shells. Existing door portals, interaction targets, furniture, shop counters and save systems are preserved. Emissive pendants do not add real-time lights. Target-machine visual and performance review remains outstanding.


## M059 — Bell Street bespoke interior detailing
Completed a room-specific visual pass across the core Bell Street interiors. The grocery receives produce crates and dry-goods parcels; the bookshop receives shelf stock and a catalogue lectern; the tailor receives a garment rail and work surface; the diner receives counter stools and tabletop service pieces; the café receives a glazed pastry case, urn and cup stack; the reading room receives book spines and table lamps; the civic office receives pigeonhole labels and parcel trays; and the three Bell Street apartments receive additional domestic finishing. Core room portals gain consistent timber jambs and brass lintels, and public-room windows receive aligned interior mullions/sills. All additions are non-colliding MeshInstance3D props. Existing portal positions, interaction target IDs, room shells, NPCs and save schemas remain unchanged. World bounds remain 360 × 360 units (X/Z −180..+180); no district expansion or imported assets were added. GitHub Actions validation should be checked for the latest commit before treating parser/runtime validation as complete.


## M060 — Character appearance and animation quality pass
Completed a shared character presentation upgrade for the player, named residents and pedestrians. The procedural humanoid now includes a grouped, subtly animated head with facial features; improved collar/lapel/pocket and coat-tail silhouette; cuff and shoulder seam accents; trouser creases; and defined shoe soles. Locomotion now blends arm/leg swing according to movement speed, supports a reduced crouch gait, adds gentle torso lean and idle sway, and eases limbs back to rest. NPC and pedestrian appearances receive deterministic skin/hair variations based on character IDs, preserving stable identities between sessions. Nearby named residents ease their body orientation toward the player, and player shoulder-camera changes interpolate smoothly. No imported character assets, skeleton animation clips, new gameplay/save fields, or map expansion were introduced. All character details are low-cost procedural meshes; Godot 4.8 CI validation is required before marking parser/runtime validation complete.

## M061 — vehicle presentation and handling quality

Completed source changes: player sedan exterior trim and grille; lamp bezels; wheel hubcaps/lug detailing; cabin door cards, armrests, seat backs and dashboard instrumentation; matching detail pass for parked and traffic cars; smoothed steering input; speed-sensitive steering; subtle camera cornering roll. Existing drive controls, collision dimensions, traffic routes, camera handoff and save data are unchanged. Godot 4.8 CI validation is required before marking parser/headless startup status complete. In-editor visual inspection and low-end hardware frame-rate measurement remain outstanding.

## M062 — Bell Street architectural quality pass

Implemented a reusable second-stage facade detail layer in `scripts/main.gd`: ground-floor stringcourses and fascia; brass accent bands; paired entrance pilasters and transom; upper-window mullions and bracketed sills; stepped roof coping; small rooftop service vents. The pass is attached to the existing `_add_building` generation path and does not alter building shell dimensions, collision, street coordinates, portals, interactions or save data. Godot 4.8 CI and in-editor visual inspection remain required before declaring the pass fully validated.


## M063 — Bell Street architectural variation
- Added four deterministic roof crown treatments to break the repeated skyline.
- Added compact chimney stacks, cap courses and paired rooftop vents.
- Added side-elevation window surrounds and glazing on qualifying town-centre buildings.
- Added masonry corner quoins and a side stringcourse.
- Added layered visual shop-display forms behind existing ground-floor glazing.
- Added a rear service-elevation band for secondary-view completeness.
- Scope is restricted to the original central town block; no new district or map expansion.
- All additions are visual-only MeshInstance3D children; existing collision, portals, interaction IDs and save data are unchanged.
- Automated Godot 4.8 validation pending for this commit.

## Milestone 064 — Runtime screenshot verification pipeline

- Added `scripts/ci_capture.gd`, a SceneTree runner that instantiates the project's real `scenes/main.tscn` entry scene.
- Waits 180 rendered frames for procedural world construction, player creation, and camera initialization before reading the actual root viewport texture.
- Captures the player's in-game camera at the project's configured 1280 × 720 resolution and writes `artifacts/bell-street-runtime.png` plus a capture manifest.
- Updated GitHub Actions to install Xvfb/Mesa, launch Godot 4.8 using the Compatibility renderer with a virtual display, and publish the capture directory as the `mremake-runtime-capture` workflow artifact.
- Retained the headless import/parser and headless main-scene checks as separate gates; a headless pass does not count as a screenshot.
- Verification status: source and workflow committed; the new workflow run must complete and its artifact must be inspected before claiming a successful visual capture. The Linux CI image is not a measured performance result for the target Windows/Intel HD PC.

## Milestone 065 — Fix discovered by real scene capture

- Inspected the failed M064 runtime-capture job logs rather than treating the missing screenshot as a display-driver issue.
- Found a GDScript parse error: duplicate `_add_period_street_sign(at, wording)` declarations in `scripts/main.gd` (original near line 485 and redundant duplicate near line 4258).
- Removed only the later duplicate helper; retained the earlier implementation already used by the world builder.
- Added `--audio-driver Dummy` to the virtual-display capture command to avoid dependence on an audio device in CI.
- The original headless import and scene launch had passed, demonstrating why the real rendering stage is necessary.
- Verification remains pending until a new workflow completes and produces an inspectable PNG artifact.

## Milestone 066 — Dynamic day/night presentation

- Added `scripts/day_night_controller.gd` and connected it to the existing 24-hour world clock.
- Sun angle and energy now follow the clock, with subdued night lighting and brighter daytime illumination.
- Added dawn/dusk color blending to direct light, sky horizon, and fog.
- Ambient illumination and fog density shift with daylight to preserve visibility without expensive post-processing.
- The controller updates only when the world clock advances, not every frame.
- Existing clock speed, player controls, map, save data, and world geometry remain unchanged.
- Runtime visual verification is still being established through the M064 capture pipeline; lighting code is committed but not yet visually signed off.

## Milestone 067 — Runtime parser corrections

- Fixed all type-inference parse errors reported by the M065 display-backed capture logs in `scripts/main.gd`.
- Added explicit float types for side-window offsets, window-pane offsets, kerb segment midpoints/lengths, gutter offsets, and Bell Street window positions.
- Converted nested segment array values to floats before arithmetic; resulting geometry calculations retain the same numeric values.
- These errors were not exposed by the prior headless import/scene checks, reinforcing the need to load the main scene script in the actual rendering process.
- Verification awaits the latest display-backed workflow run and its PNG artifact.

## Milestone 068 — Complete procedural kerb typing

- The next display-backed run identified two remaining untyped segment midpoint/length expressions in the second connector loop.
- Explicit float annotations and conversions are now applied to both kerb segment loops.
- No street coordinates, kerb dimensions, or gutter placements were changed.
- The latest runtime capture run must confirm that the main scene script now loads before visual acceptance.

## Milestone 069 — Character and navigation script corrections

- Added explicit Color types to resident and pedestrian skin/hair palette selection.
- Added the missing `_emit_navigation_summary(position)` helper to NavigationManager, forwarding through the existing `get_waypoint_summary` method and signal.
- Preserved stable character-ID appearance selection, navigation signals, waypoint distances, and save restoration behavior.
- Latest runtime capture must still be rerun to discover any further load-time issues; no rendered screenshot is claimed yet.


## M070 — Bell Street presentation and HUD refinement

- Replaced the oversized always-on status stack with a narrower, lower-opacity district HUD.
- Added an Empire Bay / Bell Street title and shortened the visible control legend.
- Kept wallet, stamina, clock, position, route and chapter information visible by default.
- Moved schedule, neighbourhood activity, transit, traffic, signal, railway and retail telemetry behind an **F1** details toggle.
- Anchored the interaction prompt, vehicle status and dialogue panel to viewport edges rather than fixed 1280×720 coordinates.
- Balanced the procedural sky, daylight ambient energy and fog for improved street-level separation; no extra realtime lights or post-processing were added.
- Actual M069 main-scene capture was inspected before this pass. M070 requires its own display-backed capture and parser run before visual acceptance.


## M071 — Bell Street street-level finish

- Refined the reusable humanoid kit with shoulder tailoring, coat-front piping, chest seams, cuff fasteners, shoe toe caps and a rear coat seam.
- Added footway stone-course lines and staggered paving joints along Main Avenue.
- Added shallow curbside drainage grates with individual ribs.
- Added ringed utility access covers near the civic approach.
- All additions use lightweight primitive meshes, avoid new collision bodies and do not alter player/NPC navigation, vehicle movement, save data or map dimensions.
- The changes target the exact shortcomings observed in the M070 runtime capture: blocky clothing silhouette and visually empty foreground paving.
- M071 parser, headless scene and actual runtime capture are pending its CI run.


## Milestone 072 — Bell Street facade identity and foreground public realm

- Added five deterministic architectural identity variants to the central building set: projecting bay window, art-deco medallion and brick piers, shallow balcony rail, upper parapet panel, and paired corner-pier treatment.
- Added continuous floor-level masonry bands, window lintels, sash mullions and transom rails, paired rainwater downpipes, service boxes, selected entrance hoods with bracket supports, parapet caps and side-return masonry.
- Added transverse south-footway stone courses and staggered paving joints in the default camera approach.
- Added three shop entrance threshold pads with tile joints, four cast-iron corner bollards, two inset utility covers with rings, sidewalk edging, and balanced newspaper-bin-planter groupings.
- All additions are visual-only and low-cost. Existing collision, route, navigation, interaction and save systems remain unchanged.
- Runtime capture and Godot parser/import gates are required before visual acceptance.


## M073 — character articulation refinement

The shared humanoid visual now keeps hands and lower-leg details attached to their animated limb pivots, eliminating the detached-hand/foot appearance during gait. Coat-tail panels respond subtly to walking and return to neutral at rest. Small period tailoring details add collar points, a tie knot and sideburns. No new physics bodies, animation system dependencies, collision changes, input changes, save fields or route changes are introduced. Display-backed capture and Godot 4.8 validation are pending.

### M074 — Bell Street architectural depth pass
- Added varied roof-access housings and rooftop water tanks with supports.
- Added capped roof vents and short roof-edge guard rails.
- Added selected canvas shop canopies with brass edges and supports.
- Added projecting enamel blade signs and small window-box planters.
- Geometry is attached to existing central buildings; no new collision bodies, navigation changes, or external assets.
- Runtime validation: pending for this commit.

### M075 — Bell Street facade depth and material variation
- Added five deterministic masonry colour families to the central commercial block.
- Added recessed window reveals, projecting stone jambs, deep sills and lintels.
- Added upper-window sash transom bars and layered shopfront plinth panels.
- Added a separate entrance surround, brass address plaque, paired lantern housings and a continuous fascia line.
- Existing footprints, collision envelopes, roads and navigation remain unchanged.
- Runtime validation: pending for this commit.

## M076 — Bell Street civic street composition
- Added paired stone tree pits and low-cost tree crowns at the outer sidewalk edges.
- Added a pillar post box, glazed telephone kiosk, public clock, fire hydrant, civic notice case, and paired enamel direction plates.
- Kept all additions visual-only; existing collision, navigation, door targets, and road geometry are unchanged.
- Pending automated Godot 4.8 validation and actual runtime capture.

## M077 — Bell Street shop-window merchandising
- Grocery: produce crates, coloured produce forms, and a fresh-daily window board.
- Bookshop: three display shelves, varied upright book spines, and a brass reading lamp.
- Tailor: display form, garment rail with coat silhouettes, and folded fabric bolts.
- Added a shared brass display rail to unify the window exhibits.
- Existing shop entrances, interaction IDs, interior rooms, and collision remain unchanged.
- M076 follow-up: corrected typed street-composition values and helper colour arguments after runtime capture exposed those issues. The original M076 workflow's parser and headless stages passed, but its display-backed capture failed; revalidation is required.
- M077 validation and runtime capture pending.


## Milestone 078 — Bell Street shop roofline differentiation

- Added a reusable roofline detail pass to the three Bell Street shopfronts.
- Added a continuous limestone coping course and projecting cornice.
- Added three distinct parapet profiles selected by shop variant.
- Added paired brick chimney stacks with separate stone rain caps.
- Added low-profile roof ventilators, a roof access hatch, and brass pull plate.
- Added corner roof piers and a small central finial.
- All additions are visual-only low-poly geometry; no collision, shop interaction, entrance, or pedestrian route changes.
- Corrected M077's two streetscape material typing errors before this milestone's validation run.
- GitHub Actions Godot 4.8 parser, headless scene, and actual viewport capture are the acceptance checks; screenshot status is recorded from the resulting run.


## Milestone 079 — Upper-storey window craftsmanship

- Added a dedicated upper-storey sash-window detail pass to the central Bell Street building kit.
- Added ten detail groups: pale stone architraves, recessed shadow reveals, vertical mullions, horizontal meeting rails, projecting sills, sill brackets, keystones, apron panels, selected iron window guards, and brass corner bosses.
- The pass skips the ground-floor retail openings, preserving shop windows, doors, and interaction positions.
- Geometry remains low-poly and visual-only; building collision and pedestrian navigation are unchanged.
- Validation is pending the M079 GitHub Actions Godot parser, headless scene, and runtime capture workflow.

## M080 — Corner architecture and side elevations

- Added a dedicated central-city side-elevation pass to the existing procedural facade pipeline.
- Wrapped corner piers, alternating masonry quoins and two horizontal stringcourses around both side elevations.
- Added recessed upper side sash windows with stone surrounds, shadow reveals, brass meeting rails, projecting sills and paired brackets.
- Returned parapet coping across the side-wall roof edge; added rear-corner rainwater stacks, brackets and shoes.
- Added deterministic variants for recessed service doors, ventilator panels, vertical facade joints and corner lantern plaques.
- All additions are non-colliding visual meshes; building footprints, doors, navigation, interactions and save data are unchanged.
- Automated parser, headless scene and display-backed capture validation are pending for this commit.

## M081 — Masonry and neighbouring-facade transitions

- Added a dedicated facade-transition pass to the central Bell Street building pipeline.
- Added recessed party-wall seams and dressed vertical seam beads to distinguish adjacent properties.
- Returned the shop-level plinth at both front corners and capped it with projecting stone courses.
- Added stepped cornice end blocks and belt-course end stops to avoid abrupt facade-band terminations.
- Added entrance threshold end stones, deterministic enamel address tablets and selected low-profile service grilles.
- Finished the parapet transition with a centre seam and paired cap bosses.
- All details are attached to the existing building body and remain non-colliding; no footprint, doorway, navigation, interaction or save changes.
- Automated validation and actual runtime capture are pending.


## M082 — Bell Street shop entrance identity

- Added a shared entrance-finish pass for the grocery, bookshop and tailor.
- Added paired limestone jambs and cap blocks, a projecting lintel, recessed transom glazing and brass transom muntins.
- Added a vertical brass door pull and dark kick plate.
- Added distinct enamel entrance-number plaques and compact opening-hours plates.
- Added trade-colour crest medallions and a brass display caption rail.
- Kept all additions deterministic and visual-only; shop interaction IDs, portal transforms, collision, navigation and save data are unchanged.
- Automated import/parser, headless launch and display-backed capture are pending.


## M083 — Period timber retail doors

- Added stained-oak door leaves to the grocery, bookshop and tailor entrances.
- Added recessed upper glazed lites with oak stiles and cross rails.
- Added paired moulded lower panels and narrow perimeter mouldings.
- Added brass push plates, key escutcheons and three hinge leaves per door.
- Added brass threshold strips and small trade-name glazing labels.
- Kept the pass deterministic and visual-only; existing entrance hardware, shop browse targets, portal transforms, collision and save data are unchanged.
- Godot import/parser, headless scene launch and display-backed runtime capture are pending.


## Milestone 084 — Bell Street retail display finish

- Added continuous dark display plinths and brass sill beads to all three Bell Street shop windows.
- Added pale stone display-bay returns and fine brass pane-divider rails.
- Added individual enamel captions for the grocery, bookshop, and tailor.
- Added grocery crate slats and basket silhouettes.
- Added an open-book display, lectern accents, and title cards to the bookshop.
- Added tailor garment lapels, buttons, and a shaped presentation plinth.
- Added low-profile display housings, brass corner rosettes, and an upper trim bead.
- Kept all details deterministic, non-colliding, and independent of shop interaction, portal, save, and navigation state.
- Validation: Godot 4.8 import/parser, headless main-scene launch, and display-backed runtime capture are required; report visual verification only after inspecting the produced screenshot.


## Milestone 085 — Bell Street shop approach and footway

- Added a continuous stone forecourt across the central shop frontage.
- Added contrasting perimeter bands and modular paving joints.
- Added separate stone landing pads and brass nosings at all three entrances.
- Added three period A-frame boards with business-specific messages.
- Added a compact iron newspaper rack and display papers.
- Added an umbrella stand with three muted umbrella forms.
- Added paired cast-iron bollards at the outer ends of the retail row.
- Kept all new geometry visual-only and non-colliding; the bus stop, shop prompts, doorway clearances, portal transforms, navigation, and save state are unchanged.
- Validation pending: Godot 4.8 import/parser, headless main-scene launch, and display-backed runtime screenshot capture.


## M086 — Bell Square civic focal point

- Added a compact octagonal stone fountain at the centre of the existing public square.
- Added a layered basin, still-water surface, brass rim, stepped pedestal, upper bowl and finial.
- Added eight radial paving inlays and a Bell Square dedication tablet facing the reading-room approach.
- All elements are deterministic, low-poly and visual-only. No collision, lighting, interaction, portal, navigation, or save systems were changed.
- Validation: Godot 4.8 import/parser, headless main-scene launch, and display-backed runtime capture.


## M087 — Bell Square public-realm finish

- Added a flush octagonal paving apron and two concentric perimeter details around the M086 fountain.
- Added four approach stones aligned to the square axes, paired low-backed stone seats, brass seat end caps, four iron drain grilles with inset bars, two low lantern plinths and brass approach studs.
- Kept additions low-poly, deterministic and visual-only. No collision, interaction, navigation, portal or save systems were modified.
- Adjusted `scripts/ci_capture.gd` to temporarily frame Bell Square during the actual runtime screenshot. This is CI-only camera positioning and does not affect the player's normal camera or saved state.
- Validation gates: Godot 4.8 import/parser, headless main-scene launch, display-backed runtime capture and artifact publication.


### M087 validation correction

- Corrected the `_add_streetscape_box` arguments to pass `Color` values while retaining `StandardMaterial3D` resources for mesh overrides.
- Explicitly typed the seat X coordinate as `float` for Godot 4.8 static analysis.
- Raised the eight M086 radial inlays above the M087 apron surface so the paving detail is not buried.
- The initial M087 display-backed run failed at script parsing; the corrected source is committed and requires a fresh CI validation before runtime approval.


## M088 — Bell Square civic furniture
The civic square now includes a detailed public notice case and a separate book-exchange cabinet. Both are low-cost static presentation geometry; no new collision, navigation, or frame-loop systems were introduced. Runtime capture and CI validation are pending for this revision.


## M089 — Bell Square streetscape finish
The square now has two cast-iron litter bins with enamel civic marks, four low stone bollards, a three-loop bicycle stand, and a compact reading-room direction marker. The additions are static presentation geometry; no new collision or navigation systems were introduced. CI validation and runtime capture are pending.


## M090 — Reading room side elevation
Added a coherent side-elevation treatment to the exposed east wall: stone base, belt course, cornice, three framed glazed windows, brass muntins/transoms, and a detailed rainwater downpipe assembly. No collision, navigation, or interaction changes. CI validation and capture pending.


## M091 — Bell Square reading-room entrance frontage
- Added paired limestone entrance piers, stepped lintel and brass crown detail.
- Added paired oak door leaves with recessed upper glazing, moulded lower panels, brass pull plates and handles.
- Added a dressed stone threshold, shallow approach steps, paired lantern housings, and an enamel civic plaque.
- Added fine threshold joints and sill trim while preserving the existing reading-room portal, collision, navigation and interaction IDs.
- All additions are static, visual-only geometry; Godot CI validation and runtime capture are tracked by the M091 workflow.


## M092 — Reading-room ground-floor facade
- Added a continuous dressed-stone plinth with projecting cap course and an upper masonry stringcourse.
- Added paired end pilasters and capitals to terminate the public elevation.
- Framed both existing display windows with stone jambs and lintels; added projecting sills and support brackets.
- Added brass transoms, vertical iron mullions, and a restrained civic nameplate.
- Kept the existing glazing, M091 entrance, portal transform, interaction IDs, and square circulation unchanged. All new pieces are static and non-colliding.

## M093 — Bell Square reading-room upper facade
- Added three balanced upper sash-window bays with dressed-stone surrounds, recessed glazing, lintels and sills.
- Added brass transoms, iron mullions, paired upper pilasters and four recessed masonry panels.
- Added a layered projecting cornice, dentil rhythm, raised central parapet coping and two roof ventilators.
- Geometry is static and non-colliding; existing entrance, ground-floor details, side elevation and interactions remain unchanged.
- Godot CI import/parser, headless launch and graphical viewport capture are the validation gates for this milestone.

## M094 — Reading-room roof and elevation continuity
- Added a low-profile roof deck and raised front/east roof curbs.
- Returned the front cornice around the east corner and added a matching east-side fascia and coping cap.
- Added a small roof hatch and louver slats to the existing ventilators.
- Finished the east rainwater hopper, lower shoe and pipe strap.
- All additions are visual-only and non-colliding; existing routes, portal and building interactions are unchanged.

## M095 — Reading-room material readability
- Added recessed upper-window reveals and two inset glazing panes per bay.
- Added restrained glass reflection strips, lintel keystones and brass sill end-caps.
- Added upper corner quoins and a continuous shadow course below the cornice.
- Refined ground-floor display glazing with darker inset panels and reflected panes.
- Uses dedicated static materials and simple box meshes; no new lights, collision or gameplay dependencies.


## M096 — Reading-room entrance detail pass
- Added shadowed inner jamb reveals and layered oak mouldings on both door leaves.
- Added recessed lower panels, brass kick plates, divided upper glazing, pull hardware and hinge leaves.
- Added a framed glazed transom with brass divisions and finished the threshold with brass nosing and stone end blocks.
- Preserved the existing portal, interaction wiring, collision and circulation; all additions are static and non-colliding.


## M097 — Reading-room east elevation finish
- Added recessed reveal strips and pale lintel caps to the three existing east-side window bays.
- Added sill support brackets and refined the plinth-to-wall transition with a shadow joint and projecting cap.
- Added alternating corner quoins, downpipe clips, a cleanout cover, upper corner drip blocks and a low stone apron.
- Preserved the existing window openings, downpipe alignment, portal and square circulation. All additions are static and non-colliding.


## M098 — Completed reading-room envelope
M098 closes the rear elevation with three sash bays, a discreet service door, continuous masonry datums, corner quoins and a returned cornice. This completes the architectural detailing pass around the reading room's four elevations.


## M099 — Rear service court
M099 connects the newly detailed rear elevation to the public square with a coherent paved service court, defined edge kerbs, a shallow service-door landing, drainage detailing and a restrained staff-side plaque. No new interaction or traversal system was introduced.


## M100 — Reading-room corner and roof integration
**Implemented:** balanced west-corner quoins; front-west and rear-west masonry returns; continuous west plinth cap and shadow joint; rear plinth end returns; west and rear roof curbs with matching coping; four roof corner caps; west front cornice return; rear cornice shadow continuation; corner datum markers and drip blocks.

**Scope:** visual architecture only. No changes to footprint, interaction portals, collision, navigation, mission logic or save data. Godot 4.8 import/parser, headless scene launch and runtime viewport capture are checked by the repository workflow for this commit.


## M101 — Reading-room civic forecourt
**Implemented:** broad dressed-stone apron; pale central approach axis; paired dark border strips; six transverse paving joints; brass entrance-transition inlay; paired edge bands; linear drainage slot and grate bars; four flush corner markers; flush brass civic medallion.

**Scope:** street-level visual integration only. No changes to portal placement, fountain, collision, navigation, mission logic or save data. The repository's Godot 4.8 workflow validates parsing, headless launch and runtime capture for the resulting commit.


## M102 — Bell Square public-realm finish
**Implemented:** paired octagonal lamp feet and brass collars; two flush bench pads with perimeter joints; pale planter coping with brass inset; paired low granite lateral-entry thresholds with iron inset plates and corner shoes; north-edge pale stone course; recessed drainage line with brass grate bars.

**Scope:** visual-only civic-space finishing. Existing fountain, benches, planters, lamps, portals, collision and navigation remain in place. Godot 4.8 CI import/parser, headless scene launch and runtime viewport capture are the validation gates.


## M103 — Bell Square street-corner transitions
**Implemented:** four shallow corner aprons; pale edge bars; dark sett joints; four capped granite corner transition blocks; two south-corner drain mouths with brass ribs; four flush brass datum studs; paired southern transition bands and separation joints.

**Scope:** low-profile, visual-only public-realm details. No new collision, barriers, or route closures. Existing square access, fountain approach and building portals remain unchanged. Runtime capture remains a separate CI gate.


## M104 — Bell Square side-street frontage
**Implemented:** paired segmented side-street kerb runs; pale coping strips; kerb shadow joints; two recessed linear drainage channels; brass grate ribs; two shallow dressed-stone approach landings; four kerb end blocks; two flush brass datum plates.

**Scope:** visual-only streetscape finishing. No collision geometry or access restrictions added. Existing square routes, fountain approach, seating, planting and reading-room portals are unchanged. CI runtime capture is the visual validation gate.


## M105 — Bell Square building-to-street transitions
**Implemented:** front, west-side, east-side and rear dressed-stone apron panels; matching pale perimeter bands; dark expansion joints; transverse paving joints; four shallow corner stones; brass entrance threshold bar; paired iron end shoes.

**Scope:** static, non-colliding ground-plane integration around the public reading room. Existing door portals, collision, pedestrian routes, square furniture, fountain and save data are unchanged. Godot 4.8 CI import/parser, headless scene launch and runtime viewport capture remain the acceptance gates.


## M106 — Reading-room facade base material transitions
**Implemented:** recessed plinth shadow line; lower cap highlight; modular plinth joints; recessed display-window spandrels; pale sill rails; dark glazing gaskets; controlled glass highlights; brass sill end-pins; front-corner plinth returns; side-base shadow joints; connecting brass datum line; and low corner end shoes.

All additions are static, non-colliding visual geometry. Existing windows, entrance portal, building collision and public-square circulation remain unchanged. Godot 4.8 CI gates determine parser, scene-launch and runtime-capture status.


## Campaign expansion — The Town Chronicle
**Implemented:** expanded the story from three to eight chapters and from 12 to 32 authored objectives. New chapters cover town postal history, the Northline countryside almanac, the goods depot ledger, railway timetables, and the wildlife landscape record. The existing Ida Mercer story thread links each chapter. All 32 objective target IDs were cross-checked against the current world interaction IDs; no missing targets were found.

Campaign HUD now reports completed chapters and objectives. Save schema version 2 records campaign progress, and version-one saves that had completed the original three chapters migrate forward to Chapter IV instead of being marked as the expanded campaign's completion. Chapter rewards total $282 across all eight chapters.


## Save integrity and recovery — M108
**Implemented:** save files now use schema version 2, timestamps and SHA-256 integrity checks. Writes stage a temporary file and replace the primary only after a successful flush. Each successful replacement preserves the previous primary as a recovery backup. Loads validate the complete payload before changing live game state, reject invalid checksums and unreasonable player coordinates, and automatically recover from the backup when the primary is damaged. Recovery restores the primary without overwriting the valid backup. Version-one saves remain supported. Added an automated Godot test covering first/second saves, backup rotation, checksum tampering, recovery, backup preservation and legacy compatibility. The GitHub Actions workflow now runs this regression test before launching the game.


## Autosave and story checkpoints — M109
**Implemented:** active gameplay now creates a silent autosave every 240 seconds. Completing the opening neighborhood mission or any Town Chronicle chapter also writes a checkpoint. The pause-menu quit action writes a final checkpoint before exiting. Manual save/load feedback remains visible; autosaves do not interrupt play with dialogue. Autosave write failures are logged as warnings, and the M108 checksum/backup recovery path remains in use.


## Unified field journal — M110
**Implemented:** replaced the small mission-only panel with a scrollable Empire Bay Field Journal. It consolidates the eight-chapter Town Chronicle, the opening neighborhood mission, Rosa's parcel errand, four resident relationships and their favors, the rail freight audit, goods depot audit, rural delivery loop, retail replenishment route and store stock levels, plus discovered regions and the active navigation waypoint. Each gameplay manager now exposes a concise journal summary. The journal refreshes after world interactions and progression changes, and opens through the existing J key input action. Added automated tests for each summary and progression update; the GitHub Actions workflow runs them alongside save-system regression tests.


## M111 — Persistent community standing and reputation
**Implemented:** added a persistent community profile with five reputation ranks: New Arrival, Familiar Face, Trusted Neighbor, Community Pillar and Keeper of the Chronicle. The profile awards points for unique completed activities across the opening mission, Town Chronicle chapters, Rosa's parcel errand, resident favors, rail freight, the goods depot audit, rural delivery and retail replenishment. Event IDs are stored in a ledger so repeated interactions or duplicate signal delivery cannot award the same activity twice. Rank advancement produces an in-game notification and the Field Journal now reports rank, points, distance to the next rank and recorded activities. Save schema version 3 stores the profile and event ledger; existing version 1 and 2 saves remain supported. Added headless regression coverage for duplicate prevention, rank thresholds, notifications, journal output and save/load persistence.



## M112 — Branching story decisions and delayed consequences
**Implemented:** added a two-option narrative decision interface to three Town Chronicle moments: the missing-edition archive, the market history and the reading-room catalogue. Each decision is recorded once, validated against its authored options and saved with the player's campaign. The selected branch changes a later callback in a subsequent chapter; callback delivery is also recorded so it cannot replay after revisiting a location or loading a save. The Field Journal now lists each decision, the selected outcome and whether its later callback remains pending. Decisions use existing interaction points and pause safely while the choice panel is open. Added regression tests for invalid choices, one-time selection, branch-specific callbacks, callback replay prevention and full SaveManager persistence. Existing saves remain compatible because the new save section is optional.


## M113 — Persistent community and ambient consequences
**Implemented:** every narrative branch now has a concrete town-world effect. The selected outcome gives a named resident or civic participant a unique Chronicle memory and a persistent familiarity/relationship increase. Returning to that character produces a branch-aware response instead of a generic greeting. Each outcome also contributes a location-appropriate ambient community event, inserted into the existing low-cost world-activity cycle. Effects are rebuilt from saved story decisions on load, while a saved event ledger prevents relationship rewards from being applied twice. The Field Journal's relationship section now lists affected acquaintances and their Chronicle memories. Added regression coverage for all six branch mappings, idempotent influence, save/load persistence, branch-aware greetings and ambient event scheduling.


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


## M118 — Active community gatherings and resident attendance

- Converted the rotating calendar from announcement-only entries into timed 75-second gatherings with authored world coordinates and local attendance radii.
- Resident schedule managers register centrally and route nearby residents toward the active event during their community-place phase, using deterministic spread positions to prevent actor stacking.
- Residents outside an event's catchment retain their regular public destinations; event completion restores normal schedule routing.
- Added per-cycle attendance records, active-event countdown, start/end signals, attendee totals and Field Journal reporting.
- Calendar notices enter the ambient activity queue as priority messages without displacing story-event rotation.
- Added regression coverage for event lifecycle, attendance validation, schedule routing and safe event clearing.
- The previous M117 GitHub Actions run was cancelled; no full validation pass is claimed for that revision.


## M119 — Resident activity, facing and conversation routines

- Residents now use phase-specific authored activities: resting, reading, tending, working, observing and socializing.
- Schedule movement turns residents toward their destination; once arrived, they orient toward their focus point.
- Character visuals apply subtle activity-specific idle arm poses while preserving the existing walk/run animation blend.
- Nearby conversations acknowledge the resident's current activity, and calendar attendance temporarily changes the resident to a social gathering pose.
- Ending a gathering restores the phase's normal activity and focus; routine state is reconstructed from the current schedule rather than duplicated in save data.
- The Field Journal now includes concise summaries from active resident schedule groups.
- Removed a duplicate rural resident-arrival signal connection discovered during integration.
- Added automated tests for phase-to-activity mapping, pose propagation, movement facing, contextual dialogue and gathering override restoration.
- The M118 CI run had not completed its story-consequence test at the last check; a 90-second guard now makes a future stall fail visibly instead of consuming the entire workflow timeout.


## M120 — Pedestrian social life and neighborhood encounters

- Added a low-frequency pedestrian-life manager that detects nearby passing residents without navigation meshes or crowd spawning.
- Pedestrians and named residents pause briefly, turn toward one another and adopt a temporary socializing pose for friendly street greetings.
- Pair-based cooldowns prevent repeated encounter spam; encounters are separated by vertical floor level so indoor residents do not greet street pedestrians through building floors.
- Encounter reporting feeds the existing ambient activity queue and neighborhood HUD.
- Added a Field Journal summary API and regression coverage for proximity, timed pauses, social poses, cooldowns, floor separation and reporting.
- M120 also fixes strict GDScript type-inference errors in the story-consequence and main-world scripts exposed by the M119 validation run.


## M121 — Signal-aware pedestrian crossings and traffic flow
- Added two named pedestrian routes that traverse the marked Bell Street crossings.
- Pedestrians wait through vehicle green and amber phases and cross only during the red phase.
- Crossing occupancy is exposed to civilian traffic and the town bus so vehicles yield while a pedestrian is on the crossing.
- Added low-cost vehicle following-gap checks to reduce visual bumper overlap on the traffic loop.
- Added signal phase accessors and automated regression coverage for phase rules, crossing permission, pedestrian right-of-way and vehicle spacing.
