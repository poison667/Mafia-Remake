# MRemake — Original Open-World Narrative Prototype

A clean-start Godot 4 project for an original mid-century open-world narrative game. It uses original characters, locations, writing, and systems.

## Current status

**Milestone 026 — Northline countryside settlement.** Added a rural road branching from the west approach, a compact hamlet with farmhouse, general store, barn, old well, field plot, roadside trees and fencing, two local residents, and an enterable furnished farmhouse.

**Milestone 017 — Public square and reading room.** Added a civic plaza, enterable public reading room, catalogue and community book exchange interactions. **Milestone 016 — Living neighborhood activity.** Added ambient resident social moments, rotating neighborhood activity updates, and visible storefront status signs. **Milestone 015 — Resident memories and personal favors.** Added four distinct resident favor chains, persistent shared memories, and relationship-aware dialogue. **Milestone 014 — Neighborhood relationships.** Added persistent resident trust scores and a relationship panel.\n\n**Milestone 013 — Resident daily schedules.** Added a lightweight in-game neighborhood routine: the four residential characters rotate between their homes, the shared garden, and the residential lane. A small HUD status label shows the current neighborhood phase.\n\n**Milestone 012 — Residential life and neighborhood characters.** Added Arthur Miller, June Parker, Helen Brooks, and residential caretaker Walter Price, each with contextual dialogue. Added a shared community garden and seating area to make the residential lane feel lived in.\n\n**Milestone 011 — Residential district and enterable homes.** Extended the map into a residential lane with three distinct buildings, street furniture/lighting, readable building nameplates, mailboxes, and three furnished enterable interiors with return portals. Expanded the ground/collision footprint to 200 × 200 units to support the new district.

**Milestone 010 — Living neighborhood economy.** Added a wallet HUD, an I-key inventory panel, three shopkeeper characters, and a repeat-safe neighborhood parcel errand that rewards $12. Errand progress and shop inventory are saved with F5/F9.

**Milestone 009 — Shop interiors and local services.** All three storefronts now have separate enterable interiors, return portals, display counters, and one purchasable item each. Purchases deduct from the mission cash balance, add the item to inventory, and are included in F5/F9 saves.

**Milestone 008 — District expansion and local interactions.** Added a connected secondary street and connector, three storefronts (grocery, bookshop, tailor), and the Bell Street clock landmark. Each location has a reusable E-key interaction with first-visit and repeat dialogue. The district remains procedural and lightweight.

**Milestone 006 — District streetscape and atmosphere.** The central road now has asphalt, dashed center markings, sidewalks, a diner approach pad, street lamps, and benches. A lightweight atmosphere controller adds a procedural dusk sky, ambient sky lighting, filmic tonemapping, and subtle distance fog. These additions use simple geometry and a small number of lights to stay suitable for modest hardware.

The previous diner interior and F5/F9 save system remain in place. This is still an early prototype; Godot runtime validation is pending.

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
