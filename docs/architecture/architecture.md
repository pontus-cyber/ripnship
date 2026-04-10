# Rip & Ship — Master Architecture

## Document Status
- **Version**: 1
- **Last Updated**: 2026-04-10
- **Engine**: Godot 4.6 (GDScript)
- **Renderer**: Compatibility (required for Web export)
- **GDDs Covered**: RIP_AND_SHIP_GDD.md (master GDD)
- **ADRs Referenced**: None yet (first architecture pass)

---

## Engine Knowledge Gap Summary

**Engine**: Godot 4.6 | **LLM Cutoff**: ~4.3 | **Risk**: HIGH overall, but LOW for this project's scope.

This is a **2D UI-driven card game**. The HIGH risk domains (Jolt physics, IK, D3D12, glow rework) don't apply. What does apply:

| Domain | Risk | Relevance | Notes |
|--------|------|-----------|-------|
| UI dual-focus (4.6) | MEDIUM | HIGH — entire game is UI | Mouse focus separate from keyboard focus. Test both paths. |
| GDScript variadic/abstract (4.5) | LOW | NICE-TO-HAVE | Can use `@abstract` for base classes. Not required. |
| Compatibility renderer | LOW | CRITICAL — web export | Must use this renderer. No Forward+ features available. |
| FoldableContainer (4.5) | LOW | POSSIBLE — night phase sections | New accordion UI node, could use for binder/perks. |
| Recursive Control disable (4.5) | LOW | USEFUL — tutorial overlays | Disable interaction on background UI during coach marks. |

**No physics, navigation, networking, or 3D rendering concerns for this project.**

---

## Architecture Overview

Rip & Ship is a **screen-based 2D game** with two main phases (Day and Night) driven by a central game state machine. The architecture follows a **scene-per-screen** pattern with **Autoload singletons** for cross-cutting concerns (data, economy, save, events).

```
┌─────────────────────────────────────────────────────────────────┐
│  PRESENTATION LAYER                                             │
│  Screens: MainMenu, DayPhase, NightPhase, DayEndSummary        │
│  UI Components: OrderCard, PackScene, CardScene, ChatPanel,     │
│                 HeaderHUD, WorkspacePanel, ReceiptPopup         │
│  VFX: Particles, ScreenShake, CRTOverlay                       │
├─────────────────────────────────────────────────────────────────┤
│  FEATURE LAYER                                                  │
│  OrderManager, PackRipper, ProtectionChecker, RatingCalculator, │
│  StreamTimer, FriendSystem, NightShop, TutorialController       │
├─────────────────────────────────────────────────────────────────┤
│  CORE LAYER                                                     │
│  Economy, Inventory, Binder, PerksManager, ChatEngine           │
├─────────────────────────────────────────────────────────────────┤
│  FOUNDATION LAYER                                               │
│  ContentPackLoader, CardDatabase, SaveManager, EventBus,        │
│  GameStateManager, ThemeManager (visual identity)               │
├─────────────────────────────────────────────────────────────────┤
│  PLATFORM LAYER                                                 │
│  Godot 4.6 — Compatibility Renderer — Web/Desktop export        │
└─────────────────────────────────────────────────────────────────┘
```

---

## System Layer Map

### Foundation Layer (Autoloads — always available)

| System | Godot Node | Autoload? | Owns |
|--------|------------|-----------|------|
| **GameStateManager** | Node | Yes | Current game state (MENU, DAY, NIGHT, SUMMARY, TUTORIAL), day number, screen transitions |
| **EventBus** | Node | Yes | Global signal hub — decouples systems. All cross-system communication goes through here. |
| **ContentPackLoader** | Node | Yes | Loading content packs from `res://content_packs/`, active pack reference |
| **CardDatabase** | Node | Yes | All card data for the active content pack. Lookup by ID, filter by rarity. |
| **SaveManager** | Node | Yes | Save/load to `user://` (local storage on web). Wallet, inventory, collection, perks, tutorial state. |
| **ThemeManager** | Node | Yes | Color palette, font references, visual identity constants from GDD §3. |

### Core Layer (Autoloads — game-wide state)

| System | Godot Node | Autoload? | Owns |
|--------|------------|-----------|------|
| **Economy** | Node | Yes | Wallet balance, all money transactions (earn, spend, tips, penalties). |
| **Inventory** | Node | Yes | Pack count, sleeve count, toploader count. Buy/consume operations. |
| **Binder** | Node | Yes | Personal collection (`{ card_id: count }`), set completion checks. |
| **PerksManager** | Node | Yes | Unlocked perks list, perk effect queries, milestone checks. |

### Feature Layer (instantiated per-screen, not Autoloads)

| System | Lives In | Owns |
|--------|----------|------|
| **OrderManager** | DayPhase scene | Order queue, spawn timer, expiry timer, active order. |
| **PackRipper** | DayPhase scene | Pack opening state machine (sealed → tearing → burst → revealing → done). |
| **ProtectionChecker** | DayPhase scene | Tracks which cards have sleeves/toploaders, mistake counting. |
| **RatingCalculator** | DayPhase scene | Computes 1-5 star rating from protection mistakes. |
| **StreamTimer** | DayPhase scene | 3-minute countdown, in-game clock (12PM→8PM), urgency state. |
| **FriendSystem** | DayPhase scene | Friend mood, emergency restock pricing, call count per day. |
| **ChatEngine** | DayPhase scene | Message pools, event-driven reactions, 14 named viewers, auto-scroll. |
| **NightShop** | NightPhase scene | Pack/sleeve/toploader purchasing, personal rip flow. |
| **TutorialController** | DayPhase/NightPhase | Coach mark steps, scripted orders, forced sequences. |

### Presentation Layer (scene nodes, children of screens)

| Component | Type | Parent Screen |
|-----------|------|---------------|
| **HeaderHUD** | Control (HBoxContainer) | DayPhase |
| **OrderQueuePanel** | Control (VBoxContainer) | DayPhase |
| **WorkspacePanel** | Control (VBoxContainer) | DayPhase |
| **StatsPanel** | Control (VBoxContainer) | DayPhase |
| **ChatPanel** | Control (VBoxContainer) | DayPhase |
| **ReceiptPopup** | Control (PopupPanel) | DayPhase |
| **DayEndSummaryScreen** | Control (CenterContainer) | Standalone scene |
| **PackScene** | Control | WorkspacePanel child |
| **CardScene** | Control | WorkspacePanel child |
| **OrderCard** | Control (PanelContainer) | OrderQueuePanel child |
| **CRTOverlay** | CanvasLayer + ColorRect | Root (always-on) |
| **NightShopUI** | Control | NightPhase |
| **BinderGrid** | Control (GridContainer) | NightPhase |
| **PerksPanel** | Control (VBoxContainer) | NightPhase |

---

## Module Ownership Map

### Autoload Dependency Order (initialization)

```
1. ThemeManager      — no dependencies (loads colors, fonts)
2. EventBus          — no dependencies (signal registry)
3. ContentPackLoader — no dependencies (loads JSON from res://)
4. CardDatabase      — depends on ContentPackLoader (receives card data)
5. SaveManager       — no dependencies (reads user:// on init)
6. Economy           — depends on SaveManager (loads wallet)
7. Inventory         — depends on SaveManager (loads counts)
8. Binder            — depends on SaveManager, CardDatabase (loads collection)
9. PerksManager      — depends on Binder, SaveManager (loads unlocks, checks milestones)
10. GameStateManager — depends on SaveManager (checks tutorial_complete to route)
```

### Cross-System Communication (via EventBus signals)

```gdscript
# EventBus.gd — Global signal definitions
# All cross-system communication goes through these signals.
# Systems emit and connect here. No direct references between Feature-layer systems.

# --- Day Phase Flow ---
signal order_spawned(order: OrderData)
signal order_accepted(order: OrderData)
signal order_expired(order: OrderData)
signal pack_ripped(pack_result: PackResult)
signal card_revealed(card: CardData, position: int)
signal card_protected(card: CardData, protection_type: String)
signal order_shipped(order: OrderData, rating: int, earnings: float)
signal day_ended(summary: DaySummary)

# --- Economy ---
signal money_earned(amount: float, source: String)
signal money_spent(amount: float, source: String)
signal wallet_changed(new_balance: float)

# --- Inventory ---
signal inventory_changed(item: String, new_count: int)
signal inventory_empty(item: String)

# --- Friend ---
signal friend_called(call_number: int, cost: float)
signal friend_mood_changed(mood: int)

# --- Collection ---
signal card_collected(card: CardData)
signal set_milestone_reached(milestone: String)
signal perk_unlocked(perk: PerkData)

# --- Chat ---
signal chat_event(event_type: String, context: Dictionary)

# --- Timer ---
signal stream_time_updated(real_seconds_left: float, game_time: String)
signal stream_urgency_started()
signal stream_ended()

# --- Tutorial ---
signal tutorial_step(step_id: int, target_node: NodePath)
signal tutorial_completed()

# --- UI ---
signal screen_transition_requested(to_screen: String)
```

---

## Data Flow

### Scenario 1: Core Day Loop (Accept → Rip → Protect → Ship)

```
Player clicks "Accept" on OrderCard
  → OrderManager.accept_order(order)
     → Inventory.consume_packs(order.pack_count)
     → EventBus.order_accepted.emit(order)
        → WorkspacePanel: shows packs in workspace
        → ChatEngine: queues "order accepted" reaction

Player clicks Pack in workspace
  → PackRipper.rip_pack(pack)
     → CardDatabase.roll_pack() → returns 5 CardData (4 common + 1 hit)
     → Animation: tear → burst → reveal sequence
     → For each card: EventBus.card_revealed.emit(card, position)
        → WorkspacePanel: adds CardScene to tray
        → Economy: adds card value to running total
        → ChatEngine: queues rarity-appropriate reaction

Player drags Sleeve onto a Rare card
  → ProtectionChecker.apply_protection(card, "sleeve")
     → Inventory.consume_sleeve()
     → EventBus.card_protected.emit(card, "sleeve")
        → CardScene: shows sleeve visual
        → ChatEngine: queues "nice sleeve" reaction

Player clicks "PACK & SHIP"
  → ProtectionChecker.evaluate() → returns mistake list
  → RatingCalculator.calculate(mistakes) → returns 1-5 stars
  → Economy.process_earnings(order, rating) → returns earnings breakdown
  → EventBus.order_shipped.emit(order, rating, earnings)
     → ReceiptPopup: drops in with rating, review, earnings
     → ChatEngine: queues rating-appropriate reaction
     → OrderManager: clears active order, resumes queue
```

### Scenario 2: Day End → Night → Next Day

```
StreamTimer hits 0
  → EventBus.stream_ended.emit()
     → OrderManager: auto-ships any in-progress order
     → DayPhase: collects day stats into DaySummary
     → EventBus.day_ended.emit(summary)
        → GameStateManager.transition_to(SUMMARY)
           → DayEndSummaryScreen shown (orders, earnings, best pull, net profit)

Player clicks "Continue" on summary
  → GameStateManager.transition_to(NIGHT)
     → NightPhase scene loaded
     → NightShop: reads Economy.wallet, Inventory counts
     → BinderGrid: reads Binder.collection, CardDatabase for display
     → PerksPanel: reads PerksManager.unlocked_perks

Player clicks "Start Next Day"
  → SaveManager.save_all()
  → GameStateManager.transition_to(DAY)
     → DayPhase scene loaded fresh
     → StreamTimer.start()
     → OrderManager.start_spawning()
     → FriendSystem.reset_mood()
```

### Scenario 3: Save/Load Path

```
Save triggers: end of day, end of night, manual save
  → SaveManager.save_all()
     → Reads from: Economy.wallet, Inventory.counts, Binder.collection,
        PerksManager.unlocked_perks, GameStateManager.day_number,
        GameStateManager.tutorial_complete
     → Writes to: user://rip_ship_save_v1.json

Load triggers: game start
  → SaveManager.load_all()
     → Reads: user://rip_ship_save_v1.json
     → Pushes to: Economy, Inventory, Binder, PerksManager, GameStateManager
```

---

## Scene Tree Structure

```
Main (Node)
├── CRTOverlay (CanvasLayer + ColorRect with scanline shader)
├── ScreenContainer (Control — fullscreen, holds current screen)
│   └── [Current Screen — swapped by GameStateManager]
│
├── Autoloads (registered in Project Settings):
│   ├── ThemeManager
│   ├── EventBus
│   ├── ContentPackLoader
│   ├── CardDatabase
│   ├── SaveManager
│   ├── Economy
│   ├── Inventory
│   ├── Binder
│   ├── PerksManager
│   └── GameStateManager
```

### DayPhase Scene Tree

```
DayPhase (Control — fullscreen)
├── HeaderHUD (HBoxContainer)
│   ├── LiveBadge (Label — "● LIVE" with pulse animation)
│   ├── StreamTitle (Label — "RIP & SHIP" with Bungee font + neon glow)
│   ├── InventoryPills (HBoxContainer)
│   │   ├── PackPill (Label — "📦 5")
│   │   ├── SleevePill (Label — "🛡 20")
│   │   └── ToploaderPill (Label — "🔒 5")
│   ├── FriendMoodMeter (Label — emoji state)
│   ├── StreamClock (Label — "12:00 PM" VT323 font)
│   ├── StreamHandle (Label — "@RipNShipKing")
│   └── ViewerCount (Label — "👁 847")
│
├── GameGrid (HBoxContainer — 4 columns)
│   ├── OrderQueuePanel (VBoxContainer — ~280px)
│   │   ├── QueueHeader (Label)
│   │   └── OrderList (VBoxContainer)
│   │       └── [OrderCard instances — up to 5]
│   │
│   ├── WorkspacePanel (VBoxContainer — flexible)
│   │   ├── CustomerLabel (Label)
│   │   ├── PackValueDisplay (Label — CRT green readout)
│   │   ├── PackRow (HBoxContainer)
│   │   │   └── [PackScene instances]
│   │   ├── CardTray (HBoxContainer)
│   │   │   └── [CardScene instances — fan out left to right]
│   │   ├── SupplyShelf (HBoxContainer)
│   │   │   ├── SleeveItem (TextureRect — draggable)
│   │   │   └── ToploaderItem (TextureRect — draggable)
│   │   └── ShipButton (Button — "📦 PACK & SHIP 📦")
│   │
│   ├── StatsPanel (VBoxContainer — ~240px)
│   │   ├── WalletDisplay (Label)
│   │   ├── OrdersDoneDisplay (Label)
│   │   ├── RatingDisplay (Label)
│   │   └── ResetButton (Button)
│   │
│   └── ChatPanel (VBoxContainer — ~280px)
│       ├── ChatHeader (Label — "STREAM CHAT")
│       └── ChatScroll (ScrollContainer)
│           └── ChatMessages (VBoxContainer)
│               └── [ChatMessage instances — max 50]
│
├── ReceiptPopup (PanelContainer — overlays workspace on ship)
│
├── OrderManager (Node)
├── PackRipper (Node)
├── ProtectionChecker (Node)
├── RatingCalculator (Node)
├── StreamTimer (Node)
├── FriendSystem (Node)
└── ChatEngine (Node)
```

### NightPhase Scene Tree

```
NightPhase (Control — fullscreen)
├── NightHeader (HBoxContainer)
│   ├── Title (Label — "NIGHT PHASE")
│   └── WalletDisplay (Label)
│
├── TabContainer (TabContainer — 4 tabs)
│   ├── CardShop (VBoxContainer)
│   │   ├── PackDisplay (HBoxContainer — pack visual + price)
│   │   ├── BuyPackButton (Button)
│   │   └── PackCountLabel (Label)
│   │
│   ├── Supplies (VBoxContainer)
│   │   ├── SleeveRow (HBoxContainer — count + buy button)
│   │   └── ToploaderRow (HBoxContainer — count + buy button)
│   │
│   ├── PersonalRip (VBoxContainer)
│   │   ├── RipPackButton (Button — "$15 RIP FOR YOURSELF")
│   │   └── RevealArea (Control — card reveal here)
│   │
│   └── Binder (VBoxContainer)
│       ├── BinderGrid (GridContainer — 4×4)
│       │   └── [BinderSlot instances — 16 slots]
│       └── SetProgressBar (ProgressBar)
│
├── PerksPanel (VBoxContainer — below tabs)
│   └── [PerkRow instances — 8 perks with progress bars]
│
├── StartNextDayButton (Button — "START NEXT DAY")
│
└── NightShop (Node — logic controller)
```

---

## API Boundaries (Key Interfaces)

### CardData (Resource)

```gdscript
class_name CardData extends Resource

@export var id: String              # "common_sock", "manga_tumblord"
@export var name: String            # "Rookie Sock"
@export var card_type: String       # "UNIT", "SPELL", "SUPPORT", "BOSS", etc.
@export var rarity: String          # "common", "rare", "fullart", "manga"
@export var atk: int                # 200
@export var def: int                # 150
@export var value: float            # sell price in dollars
@export var flavor_text: String     # italic flavor text
@export var art_path: String        # path to art asset
```

### OrderData (Resource)

```gdscript
class_name OrderData extends Resource

@export var order_id: int
@export var customer_name: String       # "SockLover99"
@export var twitch_handle: String       # "@SockLover99"
@export var pack_count: int             # 1-4
@export var total_price: float
@export var spawn_time: float           # when it appeared
@export var expiry_duration: float      # 25 seconds default
```

### PackResult (Resource)

```gdscript
class_name PackResult extends Resource

var cards: Array[CardData]          # always 5 cards
var hit_card: CardData              # the non-common card (or null if all common)
var hit_position: int               # shuffle position of the hit (0-4)
var total_value: float              # sum of all card values
```

### DaySummary (Resource)

```gdscript
class_name DaySummary extends Resource

var day_number: int
var orders_shipped: int
var orders_expired: int
var day_rating: int                     # 1-5 stars
var best_pull: CardData
var gross_earned: float
var supply_costs: float
var friend_premiums: float
var net_profit: float
```

### Economy API

```gdscript
# Economy.gd (Autoload)
func get_wallet() -> float
func earn(amount: float, source: String) -> void      # emits wallet_changed
func spend(amount: float, source: String) -> bool      # returns false if insufficient
func apply_tip(base: float, rating: int) -> float      # returns tip-adjusted amount
```

### Inventory API

```gdscript
# Inventory.gd (Autoload)
func get_count(item: String) -> int                     # "packs", "sleeves", "toploaders"
func consume(item: String, count: int) -> bool          # returns false if insufficient
func add(item: String, count: int) -> void
func has_enough(item: String, count: int) -> bool
```

### Binder API

```gdscript
# Binder.gd (Autoload)
func add_card(card: CardData) -> void                   # personal collection only
func get_count(card_id: String) -> int
func get_collection() -> Dictionary                     # { card_id: count }
func get_set_completion(pack_id: String) -> float       # 0.0 to 1.0
func has_all_of_rarity(rarity: String) -> bool          # for perk checks
```

### PerksManager API

```gdscript
# PerksManager.gd (Autoload)
func is_unlocked(perk_id: String) -> bool
func get_all_perks() -> Array[PerkData]
func check_milestones() -> void                         # re-evaluates all unlock conditions
func get_effect(perk_id: String) -> Variant             # returns the perk's gameplay effect value
```

### ContentPackLoader API

```gdscript
# ContentPackLoader.gd (Autoload)
func load_pack(pack_id: String) -> bool                 # loads manifest + all card JSONs
func get_active_pack_id() -> String
func get_manifest() -> Dictionary
func get_all_cards() -> Array[CardData]
func roll_pack() -> PackResult                          # rolls 5 cards per GDD probabilities
```

---

## Content Pack File Structure

```
res://content_packs/
  laundry_day_legends/
    manifest.json
    cards/
      common_sock.json
      common_soap.json
      common_hanger.json
      common_iron.json
      common_basket.json
      rare_sock_ronin.json
      rare_detergent_sorceress.json
      rare_lint_trap.json
      rare_clothespin.json
      rare_dryer_sheet.json
      fullart_tumblord.json
      fullart_lost_sock.json
      fullart_kettle.json
      fullart_empress.json
      manga_sock_ronin.json
      manga_tumblord.json
    art/
      [card art assets — SVG or PNG]
```

---

## Key Architectural Decisions

### 1. Autoloads for Global State (not dependency injection)

For a single-developer 2D game of this scope, Autoload singletons are the pragmatic choice. The systems that need to persist across screen transitions (Economy, Inventory, Binder, Perks, Save) are naturally global. Dependency injection would add complexity without benefit here.

### 2. EventBus Pattern for Cross-System Communication

All Feature-layer systems communicate through EventBus signals, never direct references. This means:
- OrderManager doesn't know ChatEngine exists (it emits `order_shipped`, chat listens)
- PackRipper doesn't know Economy exists (it emits `card_revealed`, economy listens)
- Systems can be developed and tested independently

### 3. Screen Transitions via Scene Swapping

GameStateManager swaps the current screen scene in `ScreenContainer`. DayPhase and NightPhase are separate `.tscn` files loaded/freed on transition. This keeps memory clean and makes each phase self-contained.

### 4. Resources for Data Objects

CardData, OrderData, PackResult, DaySummary are all Godot Resources. This gives us:
- Type safety in GDScript
- Easy serialization for save/load
- Inspector editing during development

### 5. Compatibility Renderer

Required for web export (itch.io). This means:
- No Forward+ features (volumetric fog, SDFGI, etc.) — not needed for 2D
- WebGL 2 compatible
- CRT scanline effect via a simple fragment shader on a fullscreen ColorRect

### 6. Animation via Tweens (not AnimationPlayer)

Most animations in this game are procedural (pack shake, card flip, value float-up, receipt drop). Tweens are more flexible for runtime-generated animations than pre-authored AnimationPlayer tracks. AnimationPlayer may be used for looping idle animations (pack pulse, live badge blink).

---

## CRT Overlay Shader (Visual Identity Foundation)

The CRT scanline effect defined in GDD §3 runs as a CanvasLayer with a fullscreen ColorRect:

```gdscript
# Shader: scanlines + slight vignette
# Ported directly from the HTML prototype's CSS:
#   repeating-linear-gradient(0deg, transparent 0 2px, rgba(255,255,255,0.025) 2px 3px)
# This is a simple fragment shader — Compatibility renderer handles it fine.
```

---

## High-Risk Technical Items

| Item | Risk | Mitigation |
|------|------|------------|
| CSS animation → Tween porting | Timings must match prototype exactly | Extract all timing values from HTML prototype, build animation test scene |
| Card art rendering | HTML prototype uses inline SVG — need to decide SVG import vs PNG export vs Godot drawing | Start with PNG export from SVG, upgrade to runtime SVG if needed |
| Drag-and-drop (sleeve/toploader → card) | Godot's Control drag-drop API needs testing for this use case | Prototype drag-drop in isolation early |
| Web export performance | Many simultaneous tweens + particles + chat scroll | Profile on web early, set performance budget |
| Save to browser localStorage | `user://` maps to IndexedDB on web — verify persistence | Test save/load on web build in M1 |

---

## Required ADRs

**Must have before coding starts (Foundation):**
1. `ADR-001: Event Bus Signal Architecture` — defines all EventBus signals, naming conventions, payload types
2. `ADR-002: Content Pack Data Format` — JSON schema for manifests and cards, loading strategy
3. `ADR-003: Save System Format` — save file structure, versioning, migration strategy

**Should have before the relevant system is built:**
4. `ADR-004: Animation Timing Reference` — extracted timings from HTML prototype, tween vs AnimationPlayer decisions
5. `ADR-005: Card Art Pipeline` — SVG → PNG export workflow, resolution targets, rarity visual effects

**Can defer to implementation:**
6. `ADR-006: Tutorial State Machine` — coach mark system, step definitions, skip logic

---

## Architecture Principles

1. **Prototype is truth** — When in doubt about feel, timing, or behavior, reference the HTML prototype. The architecture exists to reproduce that experience in Godot, not to redesign it.
2. **Signals over references** — Feature-layer systems never hold direct references to each other. EventBus is the only coupling point.
3. **Data-driven content** — Cards, packs, chat messages, customer names, perk definitions — all loaded from data files, never hardcoded in scripts.
4. **Screen isolation** — DayPhase and NightPhase are independent scenes. No shared mutable state except Autoloads.
5. **Web-first** — Every feature must work on Compatibility renderer. Test web export early and often.

---

## Open Questions

1. **Card art format** — Should we export SVGs to PNG at fixed resolution, or attempt runtime SVG rendering in Godot? (PNG is safer, SVG is more flexible for scaling)
2. **Drag-and-drop implementation** — Godot's built-in `_get_drag_data()` / `_can_drop_data()` / `_drop_data()` vs custom input handling? Need to prototype both.
3. **Chat message data format** — Inline in GDScript arrays (simple) vs external JSON file (consistent with data-driven principle)?
4. **Screen shake implementation** — Shake the Camera2D, or shake the root Control node? Need to test what feels closest to the HTML prototype's `body.shake` CSS animation.
