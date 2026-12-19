# MRemake — World Architecture

## 1. Current world envelope

The current ground plane is a single square measuring **280 × 280 Godot world units**.

- X extent: **-140 to +140**
- Z extent: **-140 to +140**
- Planar area: **78,400 square world units**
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

M046 adds a regional bus route without expanding the world boundary. The new shuttle shares the existing lightweight bus controller but has its own route points, stop dictionary, speed, dwell time, and destination sign.

### Route geometry

All points are X/Z coordinates. The route joins the west end of Main Avenue, follows the Northline hamlet spur, uses the existing Ridgeview lower mountain-road bends, turns onto the Westfield access spur, and runs along Westfield Lane.

| Route segment | Approximate centreline |
|---|---|
| Bell Street approach | (-40, 1) to (-90, 1) |
| Northline Hamlet spur | (-88, 20) to (-90, 43) |
| Lower mountain bends | (-88, 20) → (-95, 4) → (-103, -12) |
| Westfield access road | (-103, -12) to (-43, -12) |
| Westfield Lane | (-43, -12) to (-43, -83) |
| Return | Reverses Westfield Lane and the mountain/hamlet approach to Bell Street |

### Stop locations

| Stop | Centre (X, Z) | Service area |
|---|---:|---|
| Bell Street West | route (-70, 1); shelter (-70, -7.5) | West Main Avenue |
| Northline Hamlet | route (-90, 43); shelter (-98, 43) | General Store and village well |
| Lower Mountain Junction | route (-103, -12); shelter (-111, -12) | Ridgeview/Westfield road connection |
| Westfield North | route (-43, -30); shelter (-49, -30) | Ashcroft Farm |
| Westfield Central | route (-43, -53); shelter (-49, -53) | Meadowgate and school/hall pedestrian link |
| Westfield South | route (-43, -76); shelter (-49, -76) | Brookside and southern cottages |

The bus stops at each service point for five seconds. The rural shuttle runs at a configured 6 units/second and is visual-only; it has no collision body and does not block the player. The original Bell Street Loop retains its original 5.2 units/second speed, 4.5-second stop dwell, and default destination sign.

### Pedestrian connection and implementation

A 2.2-unit-wide marked path runs beside the Northline hamlet road from the stop area toward the settlement lane. Westfield stops connect to the existing pedestrian spine and community-service paths from M045. All six shelters are offset from their route centreline onto the roadside verge; each reuses the existing bus shelter and world-interactable helper.

No new manager or external dependency is added. The existing 280 × 280 ground envelope and Compatibility renderer remain unchanged. The project still builds the full world at startup; streaming is not implemented.
