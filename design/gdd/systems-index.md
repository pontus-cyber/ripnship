# Systems Index: Rip & Ship

> **Status**: Approved
> **Created**: 2026-04-10
> **Last Updated**: 2026-04-10
> **Source Concept**: design/gdd/RIP_AND_SHIP_GDD.md

---

## Overview

Rip & Ship is a cozy time-management / progression sim built around a tight 3-minute stream day loop: accept orders → rip packs → protect rares → ship → get rated. Between days, players restock supplies, rip personal packs, and grow their binder collection to unlock perks. The game is architecturally split between a generic **Engine** (mechanics, UI, persistence) and **Content Packs** (card sets loaded as data). The mechanical scope is moderate — ~24 systems across 8 categories — but the animation and "feel" layer is critical to the game's identity.

---

## Systems Enumeration

| # | System Name | Category | Priority | Status | Design Doc | Depends On |
|---|-------------|----------|----------|--------|------------|------------|
| 1 | Visual Identity / Theme | Core | MVP | Not Started | — | — |
| 2 | Card Data System | Core | MVP | Not Started | — | — |
| 3 | Content Pack Loader | Core | MVP | Not Started | — | Card Data System |
| 4 | Animation System | Core | MVP | Not Started | — | Visual Identity |
| 5 | Save System | Persistence | MVP | Not Started | — | — |
| 6 | Economy | Economy | MVP | Not Started | — | Card Data, Save System |
| 7 | Inventory System | Economy | MVP | Not Started | — | Economy, Save System |
| 8 | Twitch Chat Panel | UI | MVP | Not Started | — | Visual Identity |
| 9 | Pack Ripping | Gameplay | MVP | Not Started | — | Content Pack Loader, Card Data, Animation, Inventory |
| 10 | Order Queue | Gameplay | MVP | Not Started | — | Economy, Content Pack Loader |
| 11 | Stream Timer | Gameplay | MVP | Not Started | — | — |
| 12 | Protection System | Gameplay | MVP | Not Started | — | Card Data, Inventory |
| 13 | Order Rating | Gameplay | MVP | Not Started | — | Protection System |
| 14 | The Friend | Gameplay | Vertical Slice | Not Started | — | Inventory, Economy |
| 15 | Night Phase | Gameplay | Vertical Slice | Not Started | — | Economy, Inventory, Binder/Collection |
| 16 | Binder / Collection | Progression | Vertical Slice | Not Started | — | Card Data, Content Pack Loader, Save System |
| 17 | Perks System | Progression | Alpha | Not Started | — | Binder/Collection, Stream Timer, Pack Ripping, Protection, The Friend |
| 18 | Workspace UI | UI | MVP | Not Started | — | Pack Ripping, Protection System, Order Rating |
| 19 | Header HUD | UI | MVP | Not Started | — | Inventory, Economy, Stream Timer, The Friend |
| 20 | Order Queue UI | UI | MVP | Not Started | — | Order Queue |
| 21 | Stats Panel UI | UI | Vertical Slice | Not Started | — | Economy, Order Rating |
| 22 | Day-End Summary | UI | MVP | Not Started | — | Order Rating, Economy, Pack Ripping |
| 23 | Tutorial System | Meta | Alpha | Not Started | — | All gameplay systems |
| 24 | Main Menu | UI | Alpha | Not Started | — | Visual Identity, Save System |
| 25 | Audio System | Audio | Full Vision | Not Started | — | All gameplay events |

---

## Categories

| Category | Description | Systems |
|----------|-------------|---------|
| **Core** | Foundation systems everything depends on | Visual Identity, Card Data, Content Pack Loader, Animation System |
| **Gameplay** | The systems that make the game fun | Pack Ripping, Order Queue, Stream Timer, Protection, Order Rating, The Friend, Night Phase |
| **Progression** | How the player grows over time | Binder/Collection, Perks System |
| **Economy** | Resource creation and consumption | Economy, Inventory System |
| **Persistence** | Save state and continuity | Save System |
| **UI** | Player-facing information displays | Twitch Chat Panel, Workspace UI, Header HUD, Order Queue UI, Stats Panel UI, Day-End Summary, Main Menu |
| **Audio** | Sound and music systems | Audio System |
| **Meta** | Systems outside the core game loop | Tutorial System |

---

## Priority Tiers

| Tier | Systems Count | Definition |
|------|---------------|------------|
| **MVP** | 18 | The complete stream day: accept → rip → protect → ship → rate. Without these you can't test the core loop. |
| **Vertical Slice** | 4 | Night Phase, Binder, The Friend, Stats Panel — completes the full day→night cycle and lets the player restock and collect. |
| **Alpha** | 3 | Perks, Tutorial, Main Menu — long-term progression and onboarding for external playtesters. |
| **Full Vision** | 1 | Audio — explicitly out of MVP scope per GDD §7. |

---

## Dependency Map

### Foundation Layer (no dependencies)

1. **Visual Identity / Theme** — colors, fonts, CRT overlay, box shadows. Every UI element references this.
2. **Card Data System** — data structures for cards, rarities, values. Everything from packs to economy references card data.
3. **Save System** — persistence for wallet, collection, inventory, perks. Needed by economy and progression.
4. **Stream Timer** — standalone clock that drives order spawning and day-end.

### Core Layer (depends on foundation)

5. **Content Pack Loader** — depends on: Card Data. Loads Laundry Day Legends from manifest + JSON files.
6. **Animation System** — depends on: Visual Identity. Pack tear, card flip, receipt drop, particles, screen shake.
7. **Economy** — depends on: Card Data (values), Save System (wallet). Central money flow for everything.
8. **Inventory System** — depends on: Economy (purchasing), Save System (persistence). Tracks packs, sleeves, toploaders.
9. **Twitch Chat Panel** — depends on: Visual Identity. Fake chat with 14 viewers and event-driven reactions.

### Feature Layer (depends on core)

10. **Pack Ripping** — depends on: Content Pack Loader, Card Data, Animation, Inventory. The signature mechanic.
11. **Order Queue** — depends on: Economy, Content Pack Loader. Customer orders with spawn timing and expiry.
12. **Protection System** — depends on: Card Data (rarity rules), Inventory (supply counts). Sleeve/toploader logic.
13. **Order Rating** — depends on: Protection System. 1-5 stars based on mistakes.
14. **The Friend** — depends on: Inventory, Economy. Emergency restock with mood escalation.
15. **Night Phase** — depends on: Economy, Inventory, Binder/Collection. Shop, supplies, personal rips.
16. **Binder / Collection** — depends on: Card Data, Content Pack Loader, Save System. Set completion tracking.
17. **Perks System** — depends on: Binder, Stream Timer, Pack Ripping, Protection, The Friend. 8 milestone unlocks.

### Presentation Layer (depends on features)

18. **Workspace UI** — depends on: Pack Ripping, Protection, Order Rating. Center panel with pack row, card tray, ship button.
19. **Header HUD** — depends on: Inventory, Economy, Stream Timer, The Friend. Top bar with inventory pills, clock, mood.
20. **Order Queue UI** — depends on: Order Queue. Left-side queue display.
21. **Stats Panel UI** — depends on: Economy, Order Rating. Right-of-center wallet and stats.
22. **Day-End Summary** — depends on: Order Rating, Economy, Pack Ripping. Stats modal at day end.

### Polish Layer (depends on everything)

23. **Tutorial System** — depends on: all gameplay systems. Scripted first day with 22 coach marks.
24. **Main Menu** — depends on: Visual Identity, Save System. Start screen with CRT intro.
25. **Audio System** — depends on: all gameplay events. SFX and music.

---

## Recommended Design Order

| Order | System | Priority | Layer | Est. Effort |
|-------|--------|----------|-------|-------------|
| 1 | Visual Identity / Theme | MVP | Foundation | S |
| 2 | Card Data System | MVP | Foundation | S |
| 3 | Content Pack Loader | MVP | Foundation | S |
| 4 | Animation System | MVP | Foundation | M |
| 5 | Save System | MVP | Foundation | S |
| 6 | Economy | MVP | Core | S |
| 7 | Inventory System | MVP | Core | S |
| 8 | Twitch Chat Panel | MVP | Core | M |
| 9 | Pack Ripping | MVP | Feature | M |
| 10 | Order Queue + Stream Timer | MVP | Feature | M |
| 11 | Protection System | MVP | Feature | S |
| 12 | Order Rating | MVP | Feature | S |
| 13 | Workspace UI | MVP | Presentation | M |
| 14 | Header HUD | MVP | Presentation | S |
| 15 | Order Queue UI | MVP | Presentation | S |
| 16 | Day-End Summary | MVP | Presentation | S |
| 17 | The Friend | VS | Feature | S |
| 18 | Night Phase | VS | Feature | M |
| 19 | Binder / Collection | VS | Presentation | M |
| 20 | Stats Panel UI | VS | Presentation | S |
| 21 | Perks System | Alpha | Feature | M |
| 22 | Tutorial System | Alpha | Polish | L |
| 23 | Main Menu | Alpha | Polish | S |
| 24 | Audio System | Full Vision | Polish | M |

Effort estimates: **S** = 1 session, **M** = 2-3 sessions, **L** = 4+ sessions.

---

## Circular Dependencies

None found. The dependency graph is a clean DAG — foundation → core → feature → presentation → polish.

---

## High-Risk Systems

| System | Risk Type | Risk Description | Mitigation |
|--------|-----------|-----------------|------------|
| Animation System | Technical | The GDD says prototype feel is the game's "soul" — porting CSS animations to Godot tween/shader equivalents at exact timings is the hardest part of this rebuild. | Port timings directly from HTML prototype CSS. Build animation test scene early. |
| Content Pack Loader | Design | The engine/content split is the most important architectural decision. Getting the data format wrong means refactoring everything later. | Define JSON schema early. Load Laundry Day Legends as the test case for every loader feature. |
| Twitch Chat Panel | Technical | 14 named viewers, event-driven reactions, multiple message pools, auto-scroll — this is a mini reactive UI system. | Prototype chat independently. Reference the exact message pools from the HTML prototype. |
| Visual Identity | Technical | CRT scanlines, box shadows, gradient fills, neon glows — achieving the HTML prototype's CSS-heavy look in Godot requires shader work. | Build a visual test scene. Use the prototype's CSS variables as direct shader/theme inputs. |

---

## Progress Tracker

| Metric | Count |
|--------|-------|
| Total systems identified | 25 |
| Design docs started | 0 |
| Design docs reviewed | 0 |
| Design docs approved | 0 |
| MVP systems designed | 0/18 |
| Vertical Slice systems designed | 0/4 |

---

## Next Steps

- [ ] Review and approve this systems enumeration
- [ ] Design MVP-tier systems first (use `/design-system [system-name]`)
- [ ] Run `/design-review` on each completed GDD
- [ ] Run `/gate-check pre-production` when MVP systems are designed
- [ ] Prototype the highest-risk system early (`/prototype [system]`)
