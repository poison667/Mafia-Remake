# MRemake — World Architecture

## 1. Current world envelope

The current ground plane is a single square measuring **360 × 360 Godot world units**.

- X extent: **-180 to +180**
- Z extent: **-180 to +180**
- Planar area: **129,600 square world units**
- Coordinate origin: **(0, 0, 0)**, in the original town core.
- Vertical axis: **Y**; horizontal world layout uses **X/Z**.
- Working scale convention: **1 world unit ≈ 1 metre** for layout planning. This is a design convention, not a measured real-world scale.

The 280 × 280 figure describes the current ground plane, not 78,400 units of fully detailed or independently traversable content. Density varies by district. The game currently builds the world as one scene at startup; world streaming and chunk loading are not implemented.

## 2. District and landmark plan

Coordinates below are approximate district anchors, not exact boundaries.

| District / system | Approximate anchor or extent | Architectural role |
|---|---:|---|
| Bell Street town core | (0, 0) | Main streets, shops, diner, civic and social spaces |
| Residential lane | Z ≈ 59–79 | Homes, gardens, resident schedules and relationships |
| Civic / public square | (48, -22) | Reading room, café, civic office and public services |
| Market district | (51, 47) | Open-air stalls and local commerce |
| Northline Hamlet | X ≈ -90 to -30, Z ≈ 68–91 | Rural settlement, homes, well and general store |
| Northline farmland | X ≈ -30 to 126, Z ≈ 96–137 | Fields, orchard, packing shed and produce logistics |
| Willow Run | X ≈ 60, Z ≈ 54–140 | Riverside corridor and farm-track bridge |
| Willow Lake | (-111, 113) | Lakeside cabins, dock and recreation loop |
| Northline woodland | X ≈ -128, Z ≈ 35–90 | Ranger cabin, forest trail and clearing |
| Ridgeview Lodge | (-128, -93) | Mountain road, lodge and valley lookout |
| Ridgeview wildlife reserve | (-91, -73) | Meadow, pond, bird hide and observation loop |
| Pine Hollow Campground | (-58, -116) | Cabins, tent pitches and shared visitor facilities |
| Railway corridor | X ≈ 50–130 | Town station, rural station and freight operations |

## 3. M042 site plan — Pine Hollow

Pine Hollow occupies a compact site in the western/north-western part of the current world envelope, approximately centred on **(-58, -116)**.

- A 5-unit-wide access track branches from the Ridgeview Lodge approach.
- The campground's main landscaped pad is approximately 42 × 26 units; the access track extends beyond this footprint.
- Reception and two rental cabins define the built edge.
- Three tent pitches occupy the open central site.
- The covered communal shelter, shared fire circle, wash block, benches and lighting form the service core.
- A signed pedestrian connection returns toward the Ridgeview countryside paths.

The site is placed away from the Ridgeview wildlife reserve's main observation points and does not require expanding the current ground plane.

## 4. Runtime architecture

The project uses a procedural world-builder pattern in `scripts/main.gd`:

1. `_ready()` creates the base town, managers, player, and district builders.
2. District functions create geometry and connect their local interactions.
3. Reusable helpers create buildings, surfaces, props, NPCs, and interactable targets.
4. `RESIDENT_SCHEDULE_SCRIPT` provides lightweight three-phase civilian routines.
5. Existing managers own persistent gameplay state such as missions, shops, social relationships, errands, and freight.

The current world is a single startup-built scene. It does not yet use streamed sectors, a tile database, scene portals between loaded regions, or an asset-addressing system.

## 5. Rendering and performance strategy

- Godot Compatibility renderer is the target for low-end hardware.
- Most environment assets are low-poly procedural meshes and simple materials.
- Ambient traffic, bus, train and wildlife set dressing avoid expensive simulation where possible.
- Static environment props should not receive unnecessary per-frame scripts.
- New districts should reuse established helpers and avoid multiplying high-cost dynamic lights, shadow casters, physics bodies, or complex navigation agents.

## 6. Scale and expansion policy

The current 280 × 280 ground plane is the baseline. Future expansion should be deliberate:

- Expand the ground plane only when a district needs space beyond the current ±140 X/Z envelope.
- Prefer filling and connecting existing districts before pushing the map boundary outward.
- Record new district anchors, access roads, approximate footprints, and system dependencies here.
- Treat world units as a consistent layout scale; do not describe the map as real kilometres without a separate scale calibration.


## 7. Milestone 043 — countryside road graph

The countryside districts now have a documented continuous route graph:

```text
Bell Street / Main Avenue
        |
Northline Hamlet
        |
Lower mountain-road junction
        |
Winding Ridgeview mountain road
        |
Ridgeview Lodge plateau
        |---------------- Pine Hollow access road
        |                         |
        |                    Pine Hollow Campground
        |                         |
        |                 New 4.8-unit connector
        |                         |
        +---------------- Ridgeview Wildlife Reserve
```

The road graph is a navigation/layout relationship, not a vehicle traffic simulation. Existing road surfaces are lightweight visual planes over the shared ground plane; the new connector follows that same approach.

### M043 connector geometry

| Segment | Approximate centre | Surface dimensions |
|---|---:|---:|
| Camp branch | (-87.5, -103) | 11 × 4.8 |
| First bend | (-82, -99.5) | 4.8 × 7 |
| Cross-link | (-86.5, -96) | 9 × 4.8 |
| Reserve approach | (-91, -90) | 4.8 × 12 |

All coordinates are X/Z, with Y omitted from the table. The new road remains within the existing ±140 world boundary.

### Wayfinding and roadside detail

Five wooden route markers identify Northline Hamlet, the lower mountain road, Ridgeview Lodge, Pine Hollow, and the wildlife reserve. Four E-key information points describe the hamlet junction, lower mountain junction, lodge junction, and campground-to-reserve connector.

The connector uses the existing procedural surface and prop helpers. It has no dedicated road physics, navigation mesh, or vehicle AI route in this milestone.

## 8. Milestone 044 — Westfield homestead district

Westfield is a compact residential-rural pocket east of the lower Ridgeview mountain-road approach. It fills part of the existing western interior rather than extending the map boundary.

### Site dimensions and road geometry

- Primary access spur: centre **(-72, -12)**, approximately **56 × 4.8 units**, joining the existing lower mountain-road surface.
- Westfield Lane: centre **(-43, -49)**, approximately **4.8 × 74 units**, running south from the access spur.
- Three property driveways: centres near **(-35.5, -30)**, **(-35.5, -53)**, and **(-35.5, -76)**; each approximately **19.8 × 4.8 units**.
- Approximate developed envelope: **X -46 to 0, Z -81 to -9** (about **46 × 72 units**, including lane frontage, driveways, houses, barns, and yards).

### Property schedule

| Property | Farmhouse centre | Outbuilding centre | Character |
|---|---:|---:|---|
| Ashcroft Farm | (-22, -30) | (-5, -29) | Warm earth walls and red-brown trim |
| Meadowgate House | (-22, -53) | (-5, -52) | Muted green-grey walls and green trim |
| Brookside Farm | (-22, -76) | (-5, -75) | Sandstone walls and neutral trim |

All listed coordinates are X/Z; farmhouse and barn dimensions are approximately 12 × 9.5 and 8.5 × 7 units respectively. Each household plot also has a vegetable garden, mailbox, named frontage, low timber boundaries, and three inspection targets.

### Civilian routine architecture

Clara Ashcroft, Thomas Meadow, and Ruth Brook each use the existing three-phase resident schedule controller. Their shared cycle moves each actor between a home position, the household garden, and Westfield Lane. No new manager, navigation mesh, or per-frame custom system is introduced.

### Connectivity and footprint

The access spur joins the lower mountain-road approach; Westfield Lane branches south from it and serves all three driveways. The district remains inside the existing **-140 to +140 X/Z** ground envelope. The world remains a single startup-built scene with no streaming or chunk loading.

## 9. Milestone 045 — Westfield community and rural services

The M045 public-service cluster occupies the open eastern side of Westfield. A pedestrian spine branches from the lane near **(-43, -18)**, runs east to **(10, -18)**, then south to the southern cottage lane at **Z = -114**. Side spurs connect the rural post point, community green, and the school/hall frontage.

### Map dimensions and placements

All coordinates below are X/Z centres; Y is omitted unless noted.

| Element | Centre | Approximate footprint |
|---|---:|---:|
| Main pedestrian link | (-16.5, -18) | 53 × 2.8 |
| North–south footpath, upper segment | (10, -52.5) | 2.8 × 69 |
| North–south footpath, southern extension | (10, -100) | 2.8 × 28 |
| Post point approach | (15, -39) | 10 × 2.4 |
| School and hall frontage path | (25, -68) | 30 × 2.8 |
| Westfield School | (20, -62) | 12 × 9 |
| Community Hall | (39, -62) | 13 × 10 |
| Community Green | (38, -39) | 19 × 16 |
| Community green approach | (29, -47.5) | 36 × 2.4 |
| Rural post point | (20, -35) | 10 × 7 |
| Southern cottage lane | (24.5, -114) | 31 × 3.2 |
| Cottage driveways | (20, -108.85), (40, -108.85) | 3 × 7.1 each |
| Ellis Cottage | (20, -101) | 10 × 8.5 |
| Finch Cottage | (40, -101) | 10 × 8.5 |

The public buildings use separate interior rooms at Y = -36, keeping their walkable interiors away from the surface-level world. Both public buildings have paired entrance/exit portals and simple furnished interiors.

### Pedestrian and civilian systems

The pedestrian network is a set of low-cost paved surfaces rather than a vehicle road or navigation mesh. Five new civilians—Edith Palmer, Robert Hayes, Nell Carter, Martha Ellis, and Peter Finch—share the existing three-phase schedule controller. Their routine destinations are home/service frontage, the community green, and the pedestrian lane.

### World boundary and technical scope

M045 does not change the existing **280 × 280** ground plane or its **-140 to +140** X/Z bounds. No new manager, external dependency, physics-heavy traffic, or world-streaming system is added. The school and hall interiors are built at startup using the existing static room geometry and portal system.

## 10. Milestone 046 — Northline Rural Link transit network

M046 adds a regional bus route using the shared visual-only town bus controller. The Rural Link connects Bell Street West, Northline Hamlet, the lower mountain junction, Westfield Lane, and—after M047—the Northline town centre.

### Original route geometry

All coordinates are X/Z. The original route follows Main Avenue to the hamlet, then returns through the lower mountain-road approach and Westfield Lane. M047 adds the town-centre branch described in section 11.

| Segment | Approximate centreline |
|---|---|
| Bell Street approach | (-40, 1) to (-90, 1) |
| Northline Hamlet spur | (-88, 20) to (-90, 43) |
| M047 town branch | (-90, 43) → (-90, 68) → (-90, 116) → (-60, 116) → (-30, 116) |
| Lower mountain bends | (-88, 20) → (-95, 4) → (-103, -12) |
| Westfield access road | (-103, -12) to (-43, -12) |
| Westfield Lane | (-43, -12) to (-43, -83) |

### Stops and operating model

The Rural Link serves Bell Street West, Northline Hamlet, Northline Town Square, Lower Mountain Junction, Westfield North, Westfield Central, and Westfield South. The town-square stop is added in M047. The shuttle runs at 6 units/second with a five-second dwell at scheduled stops. It is visual-only and has no collision body. The original Bell Street Loop retains its 5.2 units/second speed and 4.5-second stop dwell.

The world remains a single startup-built scene with no streaming or chunk loading.

## 11. Milestone 047 — Northline town centre

M047 develops the open land south of the original Northline Hamlet into a compact town centre. The layout uses existing ground and road conventions and remains within the current world envelope.

### Road network and map dimensions

All coordinates are X/Z centres; Y is omitted.

| Segment / area | Centre | Approximate dimensions |
|---|---:|---:|
| Hamlet south extension | (-90, 92) | 8 × 48 |
| Commercial street | (-54, 116) | 72 × 8 |
| Farm-track connector | (-30, 106) | 8 × 20 |
| Commercial street sidewalks | (-54, 109.5), (-54, 122.5) | 72 × 2.2 each |
| Northline Town Square | (-60, 103) | 24 × 16 |
| Square-to-street pedestrian link | (-60, 113.5) | 2.8 × 5 |
| Shopfront pedestrian walk | (-60, 126.5) | 52 × 2.4 |
| Northline Town Hall | (-80, 104) | 12 × 9 |
| Public facilities block | (-40, 104) | 8 × 5.5 |
| Northline Bakery | (-80, 134) | 12 × 8 |
| Northline Café | (-60, 134) | 12 × 8 |
| Northline Hardware | (-40, 134) | 12 × 8 |

The new north–south road extends the existing hamlet road from the settlement lane at Z≈68 to the commercial street at Z=116. The east–west street runs from X=-90 to X=-18. A short connector at X=-30 links it to the existing farm track at Z≈96. Its eastern end meets the existing countryside visitor-centre access spur at X≈-18. This creates a connected route rather than an isolated town block.

### Civic and commercial programme

Northline Town Square is a 24 × 16-unit public space with benches, lighting, a notice case, and a regional transport board. The Town Hall at (-80, 104) has an enterable meeting room and public register. The public convenience block and drinking fountain sit beside the square.

Three shopfronts occupy the north side of the commercial street: Northline Bakery, Northline Café, and Northline Hardware. Each has a separate interior room at Y=-18, a portal pair, a proprietor character, and a counter item registered through the existing shop manager. The interiors reuse existing room geometry and shop-counter systems.

### Population and public transport

Five new named civilians use the existing three-phase resident schedule controller, rotating between their home/service frontage, the square, and the commercial street. Two lightweight pedestrian loops add movement along the new street and shopfront walk.

The Northline Rural Link now serves Northline Town Square at route waypoint (-60, 116). Its branch follows the extended hamlet road and commercial street, then returns to the existing route. The Bell Street Loop remains unchanged.

### World envelope and runtime constraints

The new district occupies approximately X=-94 to -18 and Z=68 to 138, remaining inside the existing **280 × 280** ground plane and **-140 to +140** X/Z bounds. The project still creates one startup-built scene; no streaming, navigation mesh, new manager, or external dependency is introduced. The bus remains visual-only. Godot parser/runtime validation remains pending.

## 12. Milestone 048 — Northline residential quarter

M048 adds a compact residential neighbourhood east of the Northline town centre. It uses the existing house/interior portal system and keeps all new surface geometry inside the current world bounds.

### Street geometry and access

All coordinates are X/Z centres; Y is omitted.

| Element | Centre | Approximate dimensions |
|---|---:|---:|
| Residential street | (35, 72) | 90 × 7 |
| Farm-track access spur | (70, 84) | 6 × 24 |
| North/south street edge paths | (35, 67.8), (35, 76.2) | 90 × 2.2 |
| Pedestrian link from square | (-12, 103) | 96 × 2.6 |
| East pedestrian connection | (65, 89.5) | 2.6 × 27 |
| Green approach path | (76.5, 84) | 23 × 2.6 |
| Shared residential green | (88, 84) | 15 × 17 |

The residential street runs east–west and joins the existing farm-track corridor through its eastern spur at X=70. The spur is east of the four house footprints. A marked footpath reaches the neighbourhood from the town-square side, passes east of the homes, and continues to the shared green.

### Homes and public space

| Home | Exterior centre | Interior centre |
|---|---:|---:|
| Oakfield House | (0, 88) | (-100, -72, 88) |
| Maple Row House | (18, 88) | (-82, -72, 88) |
| Cedar Cottage | (36, 88) | (-64, -72, 88) |
| Linden House | (54, 88) | (-46, -72, 88) |

Each home reuses the existing residential house builder, including its entrance portal, mailbox and furnished interior builder. Each plot includes a small rear kitchen garden, simple planting rows, timber fencing, and a tree. The four residents—Daniel Oak, Clara Maple, Peter Cedar, and Martha Linden—use the existing three-phase resident schedule controller.

The shared green is centred at (88, 84), with benches, trees, a neighbourhood noticeboard and a common mail kiosk. Two lightweight pedestrian loops add movement along the street and shared green.

### Map envelope and performance

The residential surface district occupies approximately X=-10 to 96 and Z=67 to 109. The existing world remains **280 × 280 units**, with X/Z bounds -140 to +140. Home interiors use Y=-72, an underground layer distinct from the existing Northline shops (Y=-18) and Town Hall (Y=-54), while keeping their X coordinates within the ground-plane bounds. The district reuses existing procedural geometry, portals, NPCs, schedules and pedestrian scripts. No new external dependency, navigation mesh, or physics-heavy system is added. Godot parser/runtime validation remains pending.


## 13. Milestone 049 — Northline commercial and industrial district

M049 adds a second commercial frontage north of the existing Northline Town Centre. The extension uses previously undeveloped northern ground and deliberately keeps the residential quarter, farm track, Willow Run corridor, and existing goods depot in place.

### World envelope

The ground plane and floor collision are now **360 × 360 world units**, centred at the origin:

- X bounds: **-180 to +180**
- Z bounds: **-180 to +180**
- Planar area: **129,600 square world units**
- Increase over the previous 280 × 280 envelope: **80 units per side dimension** (40 units of additional reach on each edge).

The existing map remains one startup-built scene; this is a larger static ground envelope, not streamed world content.

### Commercial access and frontage

All coordinates are X/Z centres; Y is omitted.

| Element | Centre | Approximate dimensions |
|---|---:|---:|
| Northline access connector | (-4, 136) | 6 × 20 |
| Commercial avenue | (68, 145) | 140 × 8 |
| South-side sidewalk | (68, 138.5) | 140 × 2.2 |
| North-side sidewalk | (68, 151.5) | 140 × 2.2 |
| Retail frontage walk | (32, 157.5) | 72 × 2.6 |
| Northline Supermarket | (6, 166) | 20 × 12 |
| Northline Pharmacy | (30, 166) | 12 × 8 |
| Northline Home Stores | (54, 166) | 12 × 8 |
| Customer parking | (76, 168) | 18 × 16 |

The access connector meets the east end of the existing Northline commercial frontage walk. The new avenue then runs east to the warehouse/service plots. Retail entrances face south toward the frontage walk and avenue-side pedestrian system.

### Warehouse and service yard

| Element | Centre | Approximate dimensions |
|---|---:|---:|
| Warehouse loading spur | (96, 154) | 7 × 18 |
| East perimeter service road | (148, 120) | 7 × 50 |
| Avenue-to-perimeter tie-in | (143, 145) | 10 × 8 |
| Farm-track tie-in | (142, 96) | 12 × 7 |
| Loading apron | (96, 161.5) | 22 × 8 |
| Northline Trade Warehouse | (96, 171) | 22 × 14 |
| Service yard | (130, 170) | 22 × 20 |
| Warehouse office interior layer | (96, -108, 171) | 10 × 8 |

The warehouse has a covered loading edge, three stock bays/pallet positions, an office manifest, and a paired portal connection to its separate interior office. The fenced service yard stores static maintenance props and pallets; no active vehicle physics or industrial machinery simulation is introduced. The 7-unit-wide perimeter road at X=148 joins the commercial avenue to the existing farm track near Z=96. From that junction, deliveries can travel west along the farm track to the existing Northline Goods Depot spur at X≈86, so the new shopping/warehouse district joins the established freight network without routing trucks through the residential quarter.

### Population and runtime integration

Helen Morris, David Mercer, and Grace Nolan staff the supermarket/pharmacy/home stores. Victor Hayes coordinates warehouse replenishment and Patrick Cole maintains the service yard. Their routine destinations are restricted to the commercial frontage, public parking edge, loading apron, and yard. Two lightweight pedestrian loops serve shoppers and warehouse-side foot traffic.

The supermarket and two smaller shops use the existing shop manager and shop-counter purchase path. Retail interiors use Y=-90; the warehouse office uses Y=-108. The existing Northline Town Hall remains at Y=-54, and the residential interiors remain at Y=-72.

### Architecture and performance

The district reuses procedural surfaces, static building geometry, existing interior portals, shop counters, NPCs, and the three-phase resident schedule controller. The map remains a single startup-built scene with no streaming or chunk loading. The expanded ground plane is the only world-scale change; no new external dependency, navigation mesh, or physics-heavy vehicle system is added. Godot parser/runtime validation remains pending.


## 15. Milestone 050 — Northline commercial logistics

### Supply workflow

The `RetailLogisticsManager` tracks a five-stage workflow: approve the retail manifest, check the three sorted pallets, confirm the supermarket delivery, confirm the pharmacy/home-store delivery, and report to Victor Hayes at the warehouse. The final sign-off grants a one-time $22 reward and restores all three store stock ledgers to 100%.

### Stock accounting

| Store | Stock item | Initial stock |
|---|---|---:|
| Northline Supermarket | Weekly Grocery Basket | 76% |
| Northline Pharmacy | Household First Aid Kit | 82% |
| Northline Home Stores | Home Supplies Bundle | 68% |

A purchase depletes the associated stock ledger. When a ledger reaches zero, the corresponding shop counter reports that the item is out of stock until the retail replenishment run is signed off. Existing one-per-item inventory and cash checks remain in the `ShopManager`.

### Delivery route

The low-poly delivery van follows these X/Z waypoints: (96,160) → (96,145) → (148,145) → (148,96) → (86,96) → (86,87) → (86,96) → (148,96) → (148,145) → (96,145) → warehouse. It pauses at the warehouse and goods-depot junction. The van is visual-only; no physical loading, unloading, collision, or vehicle physics is simulated.

### Runtime and persistence

The main world registers the replenishment interaction points and displays the three store stock percentages in the HUD. F5/F9 saves include delivery progress, stock levels, and the last logistics message. Older save files remain compatible because missing retail data defaults to the initial stock ledger and an unstarted workflow. The implementation reuses the shop manager, cash balance, interaction dispatcher, and save manager. Godot parser/runtime validation remains pending.

## 16. Milestone 051 — gameplay usability layer

M051 adds a usability layer without changing the world footprint or district layout. The player gains stamina-limited sprinting, crouching, camera shoulder switching, mouse-wheel zoom, and a short-range camera-ray interaction prompt. The HUD adds a game clock and player X/Z position. Escape opens a pause menu with resume/save/load/quit actions. The player sedan gains forward spotlights, a generated horn tone, and a compact speed/status readout.

The features are implemented in the existing player controller, vehicle controller, and main world scripts. No additional scene assets, plugins, navigation meshes, or physics-heavy systems are introduced. The world remains 360 × 360 units (X/Z bounds -180..+180), one startup-built scene, Compatibility renderer. Local visual checks remain necessary for pause input focus, crouch clearance, and vehicle light/audio presentation.

## 17. Milestone 052 — navigation and regional map

M052 adds a navigation layer over the existing 360 × 360 world (X/Z bounds −180..+180). Twelve coordinate-backed destinations represent Bell Street, Northline, Westfield, Willow Lake, Ridgeview and Pine Hollow. The map view converts world coordinates to a 2D plan view, draws a six-interval reference grid, marks the player, plots the selected destination, and connects them with a route line. The map is a navigation abstraction, not a surveyed road network or turn-by-turn pathfinder.

The navigation manager identifies the current region, records visited regions, and provides straight-line distance and compass bearing to the selected destination. A lightweight non-colliding beacon marks the selected destination in the 3D world. Waypoint and discovery state are persisted in the existing JSON save; missing navigation data in older saves defaults safely to no waypoint and an empty discovery list.

## 18. Milestone 053 — Bell Street narrative hub

The archive story occupies the Bell Street civic square, centred around the existing public/civic district near X=48, Z=−22. Ida Mercer stands at approximately (57, −17). Three lightweight interaction props are placed at (54, −28), (62, −28), and (57, −35). These are interaction anchors, not new building footprints. The story chain reuses the existing market, civic office, and reading-room interaction nodes, keeping the narrative connected to already-built public spaces rather than creating isolated quest rooms.

The ChapterManager owns three sequential chapters and twelve target-ID objectives. Chapter completion grants a one-time reward and advances the story; save data stores chapter index, step index, completed chapter count, and terminal completion. The save manager defaults missing chapter data, so existing save files remain loadable. The narrative is a civic-history and community-records storyline, separate from the original introductory neighborhood favor and logistics activities.

## 19. Milestone 054 — Character quality standard

The shared procedural character kit remains intentionally low-cost: primitive meshes, shared material instances per actor, and no imported skeletal assets. The outfit uses a common body silhouette with a deterministic headwear variant selected from each character ID: bare head, fedora, flat cap, or bowler. Jacket lapels, hem, buttons, tie, and pocket provide period-inspired detail without increasing collision complexity. The player uses the fedora variant; named residents and pedestrians receive stable variants derived from their IDs.

The character visual node handles locomotion swing for CharacterBody3D actors, a restrained idle breathing offset for stationary actors, and a smoothed crouch scale for the player. Pedestrian movement remains route-based. Static NPCs orient toward the player only within seven world units, with a 0.22-second scan interval. This is a lightweight presentation behavior, not full gaze/face animation.

SocialManager now maintains acquaintance score, encounter count, and short memory notes for 53 named characters. The four residential favor characters retain their existing dedicated favor/relationship system. Other named characters gain first-meeting and repeat-recognition dialogue, and their acquaintance data is stored alongside existing social save data. Old saves default these new dictionaries to empty.


## 20. Milestone 055 — vehicle and interior presentation

M055 is a presentation pass over the existing Bell Street vertical slice and player sedan. The sedan remains a single lightweight CharacterBody3D with its existing movement/collision model. Its cabin now uses separate window panels and structural pillars rather than one opaque cabin block; a simple dashboard, bench seating, steering column and wheel are visible through the glazing. Wheel meshes rotate from the current signed vehicle speed. Brake and reverse lamps respond to the existing brake input and reverse velocity.

The driving camera is now a SpringArm3D rig attached to a pivot above the vehicle. It uses the world collision layer to shorten the chase distance near solid geometry. Mouse motion adjusts camera yaw/pitch independently of vehicle steering; the mouse wheel adjusts spring length, and a small steering lead is eased into the camera pivot. The player camera handoff on vehicle entry/exit remains unchanged.

A shared interior finish builder adds non-colliding rug, timber skirting, ceiling cornice and rosette meshes to the diner, original Bell Street shop interiors, public reading room, Corner Cup café and civic office. The existing room collision and portal positions are retained. Portal door visuals gain inset detailing and brass hardware. No world bounds, coordinates, save schemas, or external dependencies change; the map remains 360 × 360 units with X/Z bounds −180..+180.


## 21. Milestone 056 — Bell Street facade and public-realm kit

The Bell Street retail frontage remains on the existing three 12 × 9 × 8-unit shop shells at X = −18, 0 and +18, Z = 47. The public-facing facade is on the negative-Z side. M056 layers a shared architectural language onto these shells: a continuous stone plinth, paired pilasters, brass-toned window mullions, stone sills/headers, timber-backed signboards, striped canvas awning valances and bracket supports. Two compact wall lantern props flank each sign zone; their emissive glass is deliberately used instead of adding more real-time OmniLights. Planters sit at the outside edges of each frontage, preserving the central entrance and interaction approach.

The market at approximately (51, 47) receives matching cloth valances, canopy corner edging, simple crate display forms and a darker counter skirt. The civic square at (48, −22), approximately 28 × 20 units, receives a restrained paving-joint grid, perimeter stone bands, planters and a facade lantern at the reading-room elevation. All new details are lightweight, non-colliding meshes. No road coordinates, district boundaries, portal destinations, save schemas or map dimensions change. Existing world bounds remain X/Z −180..+180 (360 × 360 units).

## 22. Milestone 057 — Bell Street streetscape system

M057 completes a first-pass public-realm kit around the existing Bell Street street graph. Main Avenue remains centred at Z≈1 with a 12-unit carriageway; Northline Street remains centred at Z≈34 with a 10-unit carriageway. The west and east connectors remain centred at X≈−40 and X≈42, each approximately 9 units wide. The existing sidewalk bands remain in place; the new kerbs sit at the road edges, with shallow drainage channels just inside the kerb line. No street centreline, district boundary or route waypoint is moved.

The streetscape adds modular visual slab joints to the four sidewalk bands, low-profile crossing landing treatments near the controlled junctions, storm-drain grates and manhole covers outside the main wheel paths. Three enamel street-name panels orient visitors at the west/east junctions and Main Avenue. The Northline Street stop receives a compact shelter, timber bench and route board. Additional benches, bins, a newspaper box and planters are positioned along the outer sidewalk edges; the existing shop entrance approaches and bus route remain unchanged. Parking and loading lines clarify the existing apron rather than creating new road area.

All additions use procedural BoxMesh/CylinderMesh/SphereMesh/Label3D geometry and shared facade material helpers. They are visual-only, non-colliding and add no OmniLights, navigation mesh, imported assets or save fields. The ground plane remains 360 × 360 units, X/Z −180..+180, and the scene remains startup-built rather than streamed.

## 23. Milestone 058 — Interior architectural language

M058 introduces a shared procedural interior finish kit for the established room shells. It is applied through the existing `_add_interior_finish` path for the Bell Street diner, three original shops, café, reading room and civic office, and directly to the apartment, Northline shop/public-room, service office and Westfield public-room builders. The visual vocabulary is restrained and period-inspired: dark timber skirting and picture rails, lower wall panelling, shallow ceiling cross-beams, framed local prints, a low radiator with repeated fins, a perimeter floor border and a warm emissive pendant. Existing rugs, furniture, counters, room dimensions, portal transforms and interaction anchors remain in place.

The kit is generated by `_add_interior_architecture_kit` and `_add_room_visual_box`. Decorative elements are `MeshInstance3D` children without collision shapes; existing room shells retain their current collision geometry. Pendant glass uses emission rather than new `OmniLight3D` instances, avoiding a per-room realtime lighting cost. No new imported assets, navigation data, save fields, or world expansion are introduced. This is a material/architectural consistency pass, not a claim that all rooms have bespoke layouts or full physically based lighting.


## 24. Milestone 059 — bespoke Bell Street interior detailing

M059 is a focused interior-art pass over the existing Bell Street vertical slice. It does not add room shells or change the established coordinates. The three original shop interiors remain centred at X = −18, 0 and +18, Y = −18, Z = 47, each 12 × 10 units. The diner remains centred at (45, −18, 0), the reading room at (50, −18, −39), The Corner Cup at (82, −18, −20), and the Post & Civic Office at (82, −18, −50). The three residential interiors remain on their existing footprints near X = 85.5, 109.5 and 133.5, Z = 80.5.

The pass differentiates each room by function rather than repeating a single furniture kit: grocery produce crates and parcels; bookshop stocked shelf tiers and catalogue lectern; tailor garment rail and worktop; diner counter stools and tabletop service pieces; café pastry case, coffee urn and cup stack; reading-room book spines and table lamps; civic pigeonhole labels and parcel trays; and additional bed/side-drawer/worktop details in the three apartments. Core entry transitions receive matching timber jambs, brass lintels and low threshold strips. Public-room glazing receives interior mullion and sill accents aligned to the existing window elevations.

All new props use simple BoxMesh-based MeshInstance3D visuals with no collision shapes. Existing room collision, portal spawn/destination transforms, NPC placement, interaction target IDs, shop counters, save data and district geometry are unchanged. The map remains 360 × 360 units (X/Z −180..+180). No new realtime lights, imported assets, navigation data or world expansion are introduced.


## 25. Milestone 060 — shared character presentation system

M060 refines the existing reusable `scripts/character_visual.gd` assembly used by the player, named NPCs and pedestrians. The model remains a lightweight procedural collection of primitive meshes, with no imported textures, skeletal asset dependency or animation clips. The head is now grouped under a pivot so the complete facial assembly can make subtle idle/movement motions. The silhouette gains a more defined collar, lapel and pocket flap, split coat-tail accents, shoulder seams, cuff details, trouser creases and shoe soles. Stable skin and hair palettes are selected from each character ID so appearance variation is deterministic.

The visual controller derives movement intensity from the parent CharacterBody3D velocity. Arm and leg cycles blend according to speed, crouched movement uses a shorter gait, and torso lean and vertical movement remain subtle. Idle sway and return-to-rest easing reduce abrupt pose changes. Static named NPCs retain idle presentation while their body orientation eases toward a nearby player. The player's existing shoulder-side toggle now interpolates camera offset rather than snapping.

No collision dimensions, interaction logic, save fields, resident schedules, world coordinates or map bounds are changed. The renderer remains Godot Compatibility and the additions use low-cost primitive geometry.

## 26. Milestone 061 — vehicle presentation and driving refinement

M061 is a presentation/handling quality pass over the existing vehicle family, not a new vehicle-physics subsystem. The player sedan retains its 2 × 4-unit body envelope and existing CharacterBody3D collision. Its exterior receives a more legible front grille with vertical bars, fender accents, chrome beltline and lamp bezels. The cabin gains visible seat backs, door cards, armrests and dashboard gauge forms. Wheel hubs and lug details improve the wheel read at normal camera distance. Parked and traffic cars receive matching roof, hubcap and side-trim details while remaining non-colliding visual actors.

Driving input is eased to avoid abrupt steering transitions; steering authority tapers as speed rises. A small camera roll follows cornering input without changing the existing SpringArm collision handling, mouse look, zoom range or player camera handoff. Vehicle routes, collision dimensions, interaction logic, save fields, map bounds and district coordinates remain unchanged. No imported assets or additional realtime lights are introduced.

## 27. Milestone 062 — Bell Street architectural quality pass

M062 extends the existing procedural architecture kit rather than replacing or relocating the Bell Street buildings. The `_add_bell_street_architectural_detail` helper adds a coordinated mid-century facade layer to the existing building shells: limestone stringcourses, brass-toned fascia bands, paired entrance pilasters, glazed transom panels, upper-floor mullions, bracketed sills, stepped parapet coping and compact rooftop service vents. Details are attached to the building's local facade coordinates, so the existing front-facing orientation logic is retained for both rows.

All additions are lightweight `MeshInstance3D` forms without new collision shapes or realtime lights. Existing building footprints, collision boxes, road centre-lines, shopfront anchors, portals, NPC routines, save schemas and the 360 × 360-unit world bounds remain unchanged. The additional rooftop pieces are visual roofline accents, not accessible roof interiors.


## 28. Milestone 063 — Bell Street architectural variation

M063 is a controlled variation pass over the original `_build_city()` town-centre block. `_add_bell_street_silhouette_pass` is called only for building anchors with `abs(X) <= 30` and `abs(Z) <= 20`, so the shared building kit used by remote rural and industrial structures is not indiscriminately decorated. Four deterministic roof-crown profiles create stepped parapets, raised centre crowns, paired corner pavilions or a dark cap treatment. A compact chimney stack, cap, paired service vents and a rear service band complete the roof and secondary elevation. Side-facing windows, corner quoins and a brass stringcourse improve the visible return elevations. Layered display plinths and warm product silhouettes sit behind the existing ground-floor glazing. The pass adds no collision, navigation, interaction or save-state elements and does not change the 360 × 360-unit world bounds or any building footprint.

## Runtime capture and visual verification

The visual-verification workflow runs the configured main scene rather than rendering a separate mock scene. `scripts/ci_capture.gd` instantiates `res://scenes/main.tscn`, waits for procedural world construction and the player camera, then reads the root viewport texture. The GitHub Actions job supplies an Xvfb display and Mesa runtime while retaining the project's Godot Compatibility renderer. Successful output is written to `artifacts/bell-street-runtime.png` with a provenance manifest and uploaded as the `mremake-runtime-capture` artifact. This is a Linux CI capture of the actual project; it does not establish Windows-specific rendering quality or target-PC frame rate.

## Runtime capture blocker correction

The first actual display-backed execution revealed a duplicate `_add_period_street_sign` declaration in `scripts/main.gd`, which prevented the main scene script from loading. The redundant later declaration was removed while preserving the original helper. CI capture now selects the dummy audio driver because screenshot generation does not require audio output.

## Time-of-day presentation

The world clock remains owned by `scripts/main.gd`. The new `DayNightController` reads each clock update and adjusts the directional sun, WorldEnvironment ambient energy, procedural sky gradient, and fog tint. The sun and WorldEnvironment are registered in groups so the controller can bind without changing the procedural world builder's ownership. Updates happen on clock ticks (currently one game-minute half-step per real second), avoiding continuous per-frame environment work.

## Procedural geometry type safety

Nested arrays used for kerb segment ranges are explicitly converted to floating-point values before computing midpoints and lengths. Facade side/window offsets are also explicitly typed. This keeps procedural geometry deterministic while avoiding Variant inference failures when Godot loads the main scene script at runtime.

The two connector kerb loops now use the same explicit floating-point arithmetic for segment midpoints and lengths. This is a type-safety correction only; the road layout and measured geometry remain unchanged.

NavigationManager centralizes waypoint-summary signal emission through `_emit_navigation_summary(position)`, which delegates to the established summary formatter. NPC and pedestrian appearance palettes explicitly resolve to Color values before being assigned to the shared character visual component.


## M070 — HUD and atmosphere presentation

M070 changes presentation only; the 360 × 360-unit world footprint, road network, building placements, actor schedules, vehicle routes, save schema and interaction identifiers remain unchanged. The main HUD keeps core player and story status visible while optional schedule/activity/transit/traffic/signal/railway/retail telemetry is hidden until the player presses F1. Bottom-edge UI elements use viewport anchors instead of fixed screen coordinates. The day/night controller retains its clock-driven update model; only sky colour, ambient energy and fog-density targets are adjusted for clearer street-level visibility. No additional realtime lights, shadow casters, physics bodies or post-processing effects are introduced.


## M071 — street-level visual detailing

M071 is a visual-only pass within the existing Main Avenue/Bell Street footprint. The shared character visual kit gains six small tailoring meshes; the street finish adds footway course lines, staggered stone joints, shallow drainage grates and ringed utility covers. These objects do not change the 360 × 360-unit world bounds, road widths, curb positions, collision layout, actor paths, vehicle routes, interactions or persistence. New pavement details are placed along the Main Avenue footways around X ±8.9, with shallow drainage details near the existing curb lines; utility covers sit on the civic approach.


## M072 — Bell Street facade identity and foreground public realm

The central building set now receives a deterministic architectural identity treatment based on its existing world anchor. The five variants are: a projecting upper bay, an art-deco medallion with brick piers, a shallow metal balcony, an inset upper parapet panel, and paired pale-stone corner piers. Shared additions include floor masonry bands, window sash rails, downpipes, service boxes, selected entrance hoods, parapet caps and side-return masonry.

The default-camera south footway receives transverse stone courses, staggered joints, three shop threshold pads, four corner bollards, two flush utility covers, edge stones and a restrained street-furniture pair. These details do not alter the 360 × 360 world envelope, collision, navigation, road geometry or shop interaction points.


## M073 — shared character articulation

The reusable humanoid visual retains one shared procedural mesh assembly for the player, named NPCs and pedestrians. Hands now inherit arm-pivot transforms; shoes, soles and trouser creases inherit leg-pivot transforms. Coat-tail panels use two lightweight pivots and a gait-synchronised, damped rotation, returning to neutral while idle. Facial/tailoring additions are visual-only. Actor collision capsules, waypoint routes, schedules, player movement and camera hierarchy remain unchanged.

### M074 — Bell Street roofline and frontage depth
The central Bell Street building kit now layers small service structures above the parapets and more readable shopfront elements below. Five deterministic variants distribute roof-access housings, water tanks, paired capped vents, roof-edge rails, canvas canopies, blade signs, and window boxes. The pass attaches to existing building bodies and does not alter footprints, collision envelopes, road widths, or navigation.

### M075 — Central commercial facade construction
Bell Street now uses a five-family deterministic masonry palette to break up the continuous brown block appearance. Window assemblies gain dark recessed reveals, projecting jambs, stone sills and lintels, with transom bars on upper floors. Shopfronts gain layered plinth panels, a separate entrance surround, an address plaque, paired lantern housings and a continuous fascia. These are visual additions only; building footprints, collision and circulation are preserved.

## Milestone 076 — Bell Street civic street composition
M076 adds a compact public-realm furnishing layer along the outer edge of the Bell Street footway. The pair of tree pits is centred near X = -46 and +46 at Z = 13.2. Public fixtures are distributed along the same outer frontage: pillar post box (-34, 13), telephone kiosk (34, 13), public clock (25, 13), fire hydrant (-25, 13), civic notice case (-15, 13.2), and enamel direction plates near X = ±48. Coordinates are X/Z centres; Y is omitted.

The pass uses existing lightweight box, cylinder, sphere, and Label3D primitives. It adds no collision shapes, real-time lights, navigation nodes, or new interaction IDs. Existing road surfaces, kerbs, pedestrian crossings, and building footprints are unchanged.

## Milestone 077 — Bell Street shop-window merchandising
The three original Bell Street shops are located at X = -18, 0, and 18, with their street-facing glazing along the south elevation near Z = 42.9. M077 places each exhibit behind the existing display glazing: produce crates and a small sign in the grocery; three book shelves with varied book spines and a reading lamp in the bookshop; and a display form, garment rail, coat silhouettes, and folded fabric bolts in the tailor. A narrow brass rail provides a consistent visual datum across the shop windows.

The pass reuses `_add_facade_box`, `MeshInstance3D`, and low-poly primitive meshes. It does not add collision, new interaction IDs, or changes to shop interiors, doors, road layout, or pedestrian routing.


## M078 — Bell Street shop roofline kit

The grocery, bookshop, and tailor share a reusable low-poly roofline detail pass while retaining three distinct parapet profiles. The kit adds coping and cornice courses, paired chimney stacks and caps, small ventilators, a roof access hatch with brass pull plate, corner piers, and a central finial. The additions are visual-only and sit above the existing 12 × 9 × 8 shop building envelope; they do not add collision or alter the shop portal/interactable coordinates.


## M079 — Upper-storey window detail pass

The central Bell Street building kit now receives an upper-floor-only joinery pass. Each eligible sash opening gains a layered stone architrave, recessed reveal, brass mullion and meeting rail, projecting sill with brackets, keystone, and apron panel. A deterministic subset receives low iron guards. The pass intentionally excludes ground-floor retail glazing and doors, and adds no collision or navigation geometry.

## M080 — Side elevations and facade transitions

The central Bell Street building kit now treats the side elevations as finished public-facing architecture rather than blank box walls. The side pass is attached to the same local building body as the front facade, so the existing rotation of the north-facing row also rotates the new details correctly. Both side planes receive full-height corner piers, alternating stone quoins and returned stringcourses. Upper side windows use layered stone surrounds, dark recesses, brass sash rails and projecting sills with brackets. The roof coping returns along the side parapets, while rear-corner rainwater stacks and selected side service doors provide a functional architectural reading. Variants are derived from building dimensions, so the result remains deterministic without adding per-building state.

## M081 — Property boundaries and masonry transitions

The Bell Street facade kit now gives neighbouring commercial properties explicit termination details. Each central building receives a shallow recessed party-wall seam with a dressed stone bead, returned ground-floor plinth blocks, capstones, stepped cornice end blocks and belt-course end stops. Threshold stones tie the doorway zone into the plinth. A deterministic subset receives a small enamel address tablet or service grille. A parapet centre seam and paired cap bosses complete the upper transition. All geometry is authored in the building body's local coordinates, so the existing rotated row retains the same alignment without a separate orientation branch.


## M082 — Bell Street retail entrance identity

The three original Bell Street retail fronts now share a coherent entrance assembly while retaining business-specific enamel colours. The pass adds paired limestone jambs and cap blocks, a projecting lintel, recessed transom glazing with brass muntins, a brass pull, a dark kick plate, an entrance number plaque, opening-hours plate, trade crest and a low display-caption rail. All additions are placed in world coordinates against the existing shop frontage, are visual-only, and leave interaction targets, portals, building footprints and navigation unchanged.


## M083 — Timber retail door assemblies

The three Bell Street retail entrances now have distinct door leaves within the M082 limestone entrance surrounds. Each assembly uses a stained-oak slab, recessed glazed upper lite with oak stiles and cross rail, two moulded lower panels, brass push plate, key escutcheon and three hinge leaves. A brass threshold strip closes the base, while a small trade-name label sits inside the upper glazing. The assemblies are shallow world-space meshes aligned to the existing frontage and do not introduce collision, new interaction targets or portal changes.


## Bell Street storefront display layer — M084

The grocery, bookshop, and tailor at X = -18, 0, and +18 share a coordinated display-window finish. The display pass is attached to the existing storefront front plane (approximately Z = 42.5) and does not alter the building footprints, entrance transforms, shop-interaction targets, or interior portal coordinates. Retail identity remains differentiated by the existing business-specific merchandise and the M084 additions: produce crates/baskets, book display/title cards, and tailor garment accents. All new geometry is decorative and non-colliding.


## Bell Street shop approach — M085

The pedestrian forecourt occupies the existing shop-facing footway at approximately X = -30..30 and Z = 38.8..42.5, immediately south of the storefront plane. Three entrance landing pads align with the shop centres at X = -18, 0, and +18. The A-frame boards are offset from the door axes, while the newspaper rack, umbrella stand, and terminal bollards remain at the ends of the row. The additions do not move the bus shelter, alter shop interaction positions, or change interior portal destinations. All meshes are decorative and non-colliding.


## M086 — Bell Square civic fountain

The existing public square is centred at approximately X = 48, Z = -22. M086 adds a compact octagonal fountain centred at X = 48, Z = -24, with a low stone plinth, pale cap course, recessed basin, flat still-water surface, brass inner rim, stepped central pedestal, upper bowl and finial. Eight shallow radial inlays extend from the fountain into the existing paving field. A small enamel dedication tablet faces the reading-room approach. The assembly is composed from low-poly Godot primitives and adds no collision, particles, realtime lights, interaction IDs or save fields. Existing benches, planters, notice case and portal routes remain in place.


## M087 — Bell Square public-realm finish

M087 extends the M086 fountain treatment at X = 48, Z = -24. A flush octagonal apron (approximately 10.1 units across) is edged by a pale stone perimeter ring and a fine brass inner ring. Four pale approach stones align with the square axes. Two low-backed stone seats sit east and west of the apron, with brass end caps. Four compact cast-iron drain grilles with inset bars occupy the apron corners, and two low square plinths mark the north approach. All geometry is visual-only and remains within the public-square footprint. The CI capture script temporarily moves the player's camera to (63, 8.5, -8) and looks toward the fountain to produce a focused runtime verification image; this transform is applied only in the disposable CI scene instance.


M087 follow-up correction: streetscape helper calls now receive `Color` values while the apron and mesh overrides retain material resources. The eight radial inlays are raised to the apron top surface so they remain visible. The first M087 CI run exposed these source issues; the corrected revision is awaiting fresh runtime verification.


## Bell Square civic furniture — M088
- Public notice case centred at (42, -18.5), with a stone foot, cast-iron uprights, enamel header, three paper notice panels, brass lower rail, and shallow timber canopy.
- Book-exchange cabinet centred at (58, -29.1), with oak housing, dark inset face, brass pull, enamel identifier, and return-by plaque.
- Geometry is visual-only and does not alter collision, pedestrian routes, or existing interaction IDs.


## Bell Square streetscape finish — M089
- Litter bins: x=44 and 52, z=-30.1; static cast-iron bodies with raised lids, brass trim, and enamel marks.
- North approach bollards: x=37, 41, 55, 59 at z=-31; low stone cylinders with brass caps.
- Bicycle stand: three iron hoops near x=53–54.6, z=-13.7.
- Reading-room wayfinding slab: centred at (59, -14), with stone base, enamel direction panel, and brass title strip.
- All props are non-colliding; existing interaction IDs and routes remain unchanged.


## Reading room east elevation — M090
- Elevation centreline: x≈59.18, extending along z≈-45 to -33.
- Continuous stone plinth at y=0.38; belt course at y=3.42; cornice at y=8.72.
- Three window bays centred at z=-43, -39, and -35, with recessed dark glazing and brass sash details.
- Rear-corner rainwater stack near z=-33.35 with five stand-offs and a stone shoe.
- Static visual geometry; existing reading-room portal and public-square interactions remain unchanged.


## Reading room principal frontage — M091
- Front elevation plane: z≈-45.28, centred on x=50; the existing public reading-room portal remains centred at x=50.
- Entrance piers: x≈48.72 and 51.28, from y≈0 to 3.44; dressed lintel centred at (50, 3.43).
- Door leaves: x≈49.52 and 50.48, y≈1.36; upper glazed panels and lower moulded panels are visual-only.
- Threshold landing: centred near (50, -45.92), with shallow approach course extending to z≈-46.55.
- Paired lantern fittings flank the portal; an enamel civic plaque sits on the east side of the entrance composition.
- All M091 elements are non-colliding. The entrance portal, destination transform, square routes and existing sign remain unchanged.


## Reading room ground-floor facade — M092
- Principal frontage remains centred at x=50, z≈-45.25.
- Continuous plinth spans x≈41.25–58.75 at y≈0.34; projecting cap at y≈0.61; upper stringcourse at y≈3.22.
- End pilasters sit near x≈41.55 and 58.45.
- Existing display windows remain centred at x≈44.9 and 55.1. New jambs flank each opening; lintels sit near y≈3.13 and projecting sills near y≈0.48.
- Brass transoms and iron mullions overlay the existing glazing as static trim; sill support brackets sit below the glass line.
- No collision, portal, destination, or interaction changes.

## M093 — Bell Square reading-room upper elevation
The public reading room at approximately (50, 0, -39) receives a second-stage front elevation above the M092 ground-floor finish. The upper work is laid out across the 18-unit frontage, with three sash bays centred near x=44.65, 50.0 and 55.35. Stone surrounds, recessed dark glazing, brass transom rails and iron mullions establish the window module. Paired end pilasters and four narrow recessed masonry panels balance the openings. A layered cornice at approximately y=8.6, dentil blocks, a raised central parapet and two low roof ventilators complete the roof silhouette. The pass is decorative, static and non-colliding; the original portal and side elevation remain intact.

## M094 — Reading-room roof envelope
The public reading room at (50, 0, -39) receives a shallow roof deck at approximately y=9.04. The front roof curb follows the 18-unit frontage behind the M093 cornice; the east curb and coping turn the corner and meet the existing side elevation near x=59. The front cornice receives a corner return and a matching east fascia. A compact roof hatch, louver accents on the two existing ventilators, and a rainwater hopper above the east downpipe complete the roof envelope. All pieces are static visual geometry and do not add collision or alter the interior portal.

## M095 — Reading-room material treatment
The M095 pass refines the reading-room front elevation at x≈41–59 and z≈−45.5. Upper sash bays receive dark recessed reveals, paired inset glass panes and narrow reflected strips; lintels receive centred keystones and sills receive brass end-caps. Upper corner quoins articulate the facade ends. Ground-floor display windows receive inset dark glazing and narrow reflected panes, while a continuous shadow course ties the upper pilasters into the cornice. The pass uses dedicated StandardMaterial3D resources and simple BoxMesh details, without extra lighting or collision.


### M096 — Reading-room entrance assembly
The main entrance retains its original portal position and opening. The visible joinery is layered over the existing double-leaf arrangement: oak panel mouldings, inset lower panels, brass kick plates and pulls, iron hinge leaves, divided upper glazing and a framed transom. The threshold uses a brass nosing and stone end blocks. The details are decorative only and do not alter access or collision.


### M097 — East elevation detailing
The reading room's exposed east wall retains its three original side windows and rear-corner rainwater pipe. M097 adds recessed reveal strips, lintel caps, sill brackets, a defined plinth joint and cap, corner quoins, pipe clips and cleanout detail, plus stone drip blocks at both upper corners. A low apron ties the wall visually into the square paving. All pieces are decorative and non-colliding.


## M098 — Rear elevation integration
The public reading room now has a designed rear elevation: three regularly spaced sash windows, a service entrance, dressed-stone base, continuous horizontal courses, corner quoins and a cornice return. The rear treatment uses the same material vocabulary and vertical datums as the front and east side, closing the building envelope without changing its 18 × 12-unit footprint.


## M099 — Rear service court integration
A compact paved court now bridges the Bell Square paving to the reading room's rear elevation. Large-format setts, alternating pale stones, edge kerbs, a shallow service-door landing, drainage channel and corner splash pad give the staff-side frontage a complete ground-level transition. The service plaque is decorative only; no new interaction target, portal or collision is introduced.


## M100 — Reading-room corner and roof integration
The public reading room now has a coordinated four-corner architectural envelope. The west elevation receives the matching quoin rhythm, while front-west and rear-west dressed returns close exposed masonry edges. Plinth caps and shadow joints carry around the west and rear corners. The roof perimeter is closed with west and rear curb runs, consistent coping, four corner caps and matching cornice returns. These details are static presentation meshes and do not alter the established building footprint or traversal systems.


## M101 — Reading-room civic forecourt
The space between the public reading room and Bell Square now reads as a deliberate civic forecourt rather than a leftover gap. A broad dressed-stone apron carries a lighter central approach to the double doors. Dark border strips and transverse joints divide the surface into large paving panels; pale edge bands tie it to the square. A shallow linear drain, brass grate bars, threshold inlay and flush corner markers complete the ground plane. The medallion is nearly flush and remains outside the fountain approach. No collision or portal changes are introduced.


## M102 — Bell Square public-realm finish
The square's small architectural elements now share a consistent stone-and-metal language. Existing lamps receive octagonal stone feet and brass collars; benches sit on flush paving pads; planters gain pale coping with a restrained brass inset. Low granite threshold blocks mark the two lateral entries without closing them. Along the north edge, a pale boundary course and recessed linear drain establish a clean transition to the adjacent forecourt. All details are static and placed outside the fountain's central approach.


## M103 — Bell Square street-corner transitions
Each of the four civic-square corners now has a shallow sett apron with a pale dressed-stone edge and a restrained joint line. Capped granite blocks articulate the outer corners without extending into the clear pedestrian openings. The two southern corners receive compact iron drain mouths with brass ribs; flush brass studs mark the paving datums. Short pale transition bands align the aprons with the square's existing southern perimeter course. All additions are presentation-only and deliberately remain low to the ground.


## M104 — Bell Square side-street frontage
The east and west edges of Bell Square now have a consistent low kerb language. Segmented stone runs receive pale coping and a fine shadow joint; recessed linear drains sit just inside the kerb with small brass grate ribs. Shallow dressed-stone landings and pale end blocks clarify the lateral transitions without closing access. Flush brass datum plates mark the approaches while remaining below foot level. These are non-colliding presentation elements and do not change the square's route layout.


## M105 — Reading-room ground-level transitions
The public reading room's facade base now meets its surrounding civic paving through a coordinated set of front, west, east and rear apron panels. Pale perimeter bands align the four transitions; dark expansion joints and transverse courses divide the stone into readable modules. Shallow corner stones close the footprint corners, while a restrained brass threshold bar and iron end shoes complete the principal entrance edge. The additions are visual-only and leave the building footprint, portal, collision and square circulation unchanged.


## M106 — Facade base and glazing material transitions
The public reading room's ground-floor facade now has a more legible material hierarchy: a recessed shadow line separates the plinth from the wall, fine vertical joints establish a masonry module, and pale cap details connect the base to the dressed window surrounds. Beneath each display window, recessed spandrels and sill rails provide a layered transition. Dark glazing gaskets and restrained highlights add depth without additional real-time lighting or transparency. Small brass sill pins and a continuous datum accent tie the window bays to the entrance. All pieces remain static and non-colliding.


## The Town Chronicle campaign
The narrative campaign is structured as eight chapters and 32 interaction objectives. Ida Mercer's local-history project connects Bell Street's printing press, archive, market and civic records with Westfield postal history, Northline visitor routes, the regional goods depot, the railway stations and the countryside wildlife reserves. Objectives reuse existing named world-interaction targets, so the campaign adds narrative structure without requiring additional map geometry or heavyweight simulation. The HUD reports both chapter and objective completion. Campaign saves are versioned and migrate completed version-one three-chapter progress into the expanded campaign at Chapter IV.


## Persistent state and recovery
Persistent player and world-manager state is serialized through `SaveManager`. Version-two files include a system timestamp and SHA-256 checksum. Writes are staged in a temporary file before the primary is replaced, while the previous primary is retained as a recovery backup. Loads validate the save structure and checksum before applying any state. If the primary is invalid, the manager attempts the last known-good backup and restores it without discarding that backup. Version-one saves remain readable so earlier campaign progress can migrate forward.


## Autosave and progression checkpoints
The main world controller performs a silent autosave every 240 seconds of active play. Mission and Town Chronicle chapter completions trigger immediate progression checkpoints, and the pause-menu quit action saves before exiting. All automatic writes use the same version-two checksummed and backup-protected SaveManager pipeline as manual saves. Autosaves pause with gameplay and do not display interrupting dialogue.
