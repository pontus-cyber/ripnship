# Rip & Ship — Game Design Document

> Version 1.0 · Engine rebuild from HTML prototype · Target: Godot 4.x · Platform: Web (itch.io)

---

## 1. The Pitch

You're a Twitch streamer who runs a "rip and ship" trading card business. Customers send orders, you open booster packs on stream, sleeve and toploader the rare cards, and ship them out — all in 3-minute live "stream days" while a fake Twitch chat reacts in real time. Between days, you restock supplies, browse your binder, and rip personal packs to slowly complete your collection. Every set you complete unlocks perks that make the next stream easier.

**Genre:** Cozy time-management / progression sim
**Session length:** 3 minutes per stream day, ~10 minutes total per loop (stream + night)
**Win condition:** None — endless progression toward set completion
**Tone:** Stylized, chunky, retro-arcade meets anime-manga, surprisingly warm

The single most important design instruction: **the existing HTML prototype at the linked repo is the source of truth for game feel.** Animation timings, screen shake intensity, the exact pacing of card reveals, the way the chat reacts, the receipt drop-in — these are the soul of the game. Anyone reimplementing this should *play the prototype first* and refer back to it whenever a question about "how should this feel" comes up.

---

## 2. Core Architecture: Engine vs Content Packs

The most important architectural decision is the split between the **Game Engine** (mechanics, UI, persistence) and **Content Packs** (sets of cards, themes, flavor).

### Engine = generic
The engine handles: order generation, queue management, the rip mechanic, sleeve/toploader application, ratings, the night phase, the binder system, perks, save/load, the chat panel, the visual identity. It knows nothing about specific cards.

### Content Pack = a single TCG set
A content pack defines: a list of cards (with art, stats, rarities, flavor text), a pack rip animation theme, a "set" name, optional alternate visual themes, optional set-specific perks. Content packs are *data*, loaded by the engine at runtime.

**Laundry Day Legends is Content Pack #1** — the launch DLC. Future packs ("Kitchen Knights", "Bathroom Bards") are added by writing new content pack files; the engine code never changes.

This means:
- The engine ships finished and stable
- New content is content work, not engineering work
- Future monetization is possible (sell new packs)
- Players can theoretically install community-made packs later

A content pack is structured as a folder containing:
- A manifest file (set name, theme overrides, list of cards)
- One file per card (id, name, type, atk, def, rarity, value, flavor, art reference)
- Art assets for each card
- Optional: pack-specific sounds, alt fonts, themed background

---

## 3. Visual Identity (must be preserved exactly)

### Fonts (all from Google Fonts, free)
- **Bungee** — display font for titles, stat numbers, big buttons. Bold, condensed, retro-arcade.
- **VT323** — retro terminal monospace for tickets, chat, technical readouts.
- **Zen Maru Gothic** — body font, weights 500/700/900. Cute but readable.
- **Shippori Mincho** — italic serif for card flavor text and night-phase subtitles.

### Color palette (CSS variables in the prototype, port directly)
```
ink         #0f0f1e   (deep navy/black background)
paper       #f4ede0   (warm cream for tickets, receipts)
gold        #d4a017   (premium accent)
twitch      #9146ff   (Twitch purple — UI accents)
neon-pink   #ff2e93   (highlights, urgency)
neon-cyan   #00f0ff   (highlights, secondary accents)
crt-green   #39ff14   (positive feedback, money, success)
```

### Rarity colors (used for glows, borders, badges)
- **Common:** no glow
- **Rare:** `#4ecdc4` (teal/cyan)
- **Full Art:** `#ffe66d` (gold/yellow) with rainbow hue-rotation animation
- **Manga Rare:** `#ff6b9d` (hot pink) with multilayer glow + pulse animation

### General visual feel
- Heavy 3–6px solid box shadows (offset, no blur) for that arcade-poster look
- CRT scanline overlay across the entire screen (`repeating-linear-gradient` at 2–3px intervals)
- Heavy use of gradient fills for buttons and headers
- Background uses radial gradients in twitch-purple and neon-pink to give the screen depth
- Border-radius is generally 4–10px, never fully rounded
- Bungee text has 2-layer text shadows (ink + neon color) for the chunky 3D effect

---

## 4. Core Loop

```
[Main Menu] → [Day Phase: stream goes live]
                ↓
        Orders spawn in queue
                ↓
        Player accepts → packs go to workspace
                ↓
        Player rips packs → cards reveal
                ↓
        Player sleeves rares, toploaders chases
                ↓
        Player ships → receipt with stars + earnings
                ↓
        Repeat until 3-minute clock runs out
                ↓
[Day End Summary] → [Night Phase]
                ↓
        Restock packs, sleeves, toploaders
                ↓
        Optionally rip a personal pack ($15)
                ↓
        Browse binder, see perks unlock
                ↓
        START NEXT DAY → [Day Phase]
```

---

## 5. Mechanics (high level)

### 5.1 Stream Day Timer
- Each "day" is **3 real minutes** (configurable; perks can extend it)
- Maps to in-game time: 12 PM → 8 PM (8 in-game hours)
- Last 30 seconds: clock turns red and pulses urgently
- When it hits zero: any in-progress order auto-ships, day-end summary appears

### 5.2 Order Queue
- Orders spawn every ~12 seconds while stream is live
- Each order has: customer name, fake Twitch handle, pack count (1–4), total price
- Orders sit in a left-side queue with up to 5 visible
- After 25 seconds in queue, an order **expires** with a chat warning
- Per-day rating penalties for expired orders:
  - 0–1 missed: no penalty
  - 2 missed: day rating capped at 3★
  - 3+ missed: day rating drops to 1★

### 5.3 Pack Ripping
- Click an unopened pack → tearing animation (~1.2s) → burst (~0.7s) → cards reveal one by one
- Each pack contains exactly 5 cards: 4 commons + 1 "hit" card
- Hit roll probabilities:
  - 70% chance of a rare
  - 25% chance of a full art
  - 5% chance of a manga rare (the chase)
- Cards in a pack are **shuffled before reveal** so the hit can appear at any position 1–5
- Each card reveal: flip animation, glow effect proportional to rarity, value floats up to wallet display, chat reacts

### 5.4 Protection (sleeves & toploaders)
- **Common cards:** no protection needed
- **Rare cards:** require a sleeve
- **Full art / manga rare cards:** require a sleeve AND a toploader
- Mistakes deduct stars from the order rating
- "Cardinal sin": shipping a chase card with no protection at all = automatic 1★

Sleeves cost **$0.20** each. Toploaders cost **$0.70** each. Both are inventoried and bought at night. Running out mid-stream means you ship raw and take the rating hit.

### 5.5 Order Rating
After shipping, each order is rated 1–5 stars:
- **5★ Perfect:** zero protection mistakes, +15% tip bonus
- **4★ Great:** 1 minor mistake, +5% tip
- **3★ Okay:** 2 mistakes, no bonus
- **2★ Poor:** 3+ mistakes, −5% penalty
- **1★ Cardinal Sin:** chase shipped naked, −15% penalty

The receipt drops in with a customer review quote (one of several pre-written templates per star tier), the protection mistakes itemized, and the earnings breakdown. 5★ ships trigger a cash burst confetti animation.

### 5.6 The Friend (emergency restock)
If a player accepts an order they don't have enough packs for, the accept button transforms into "📞 CALL FRIEND ($X)". Clicking it instantly delivers the missing packs at a premium price.

- 1st & 2nd call of the day: **2x** base pack cost
- 3rd call: **3x**
- 4th+ calls: **4x**

Friend mood meter visible in header: 😎 chill → 😐 meh → 😠 mad → 🤬 furious. Resets every morning. Chat reacts more dramatically as he gets angrier.

### 5.7 Day-End Summary
A modal showing:
- Day rating (1–5 stars)
- Orders shipped / orders expired
- Best pull of the day
- Gross earned
- Supply costs broken down (packs + sleeves/toploaders + friend premium)
- Net profit

### 5.8 Night Phase
A separate screen with calm colors and no timer. Three sections:
1. **Card Shop** — buy booster packs ($8 each by default) for tomorrow
2. **Supplies** — buy sleeves ($0.20) and toploaders ($0.70)
3. **Personal Ripping** — spend $15 to open a pack for yourself; cards go straight to your binder
4. **Binder** — 4×4 grid of all cards in the active set, locked silhouettes for unowned, count badges for duplicates, click to view large
5. **Perks** — list of all 8 perks with progress bars for the locked ones

### 5.9 Persistent Collection ("Binder")
Tracks every card the player has personally pulled. Customer-pulled cards do NOT count — only personal rips. Survives across runs via save file.

### 5.10 Perks (8 total, unlock from collection milestones)
| Perk | Unlock Condition | Effect |
|---|---|---|
| **Foil Sense** | Pull any 1 rare | Tickets reveal the highest rarity inside before accepting |
| **Quick Hands** | Collect all commons in a set | Pack rip animation 25% faster |
| **Wholesale Buddy** | Pull any 1 full art | Pack restock cost drops by $1 |
| **Pro Sleeves** | Collect all rares in a set | Sleeves snap to nearest valid card from anywhere on the tray |
| **Reputation** | Reach 4.0★ avg over 10+ orders | +5s on stream timer per perfect ship |
| **Patient Friend** | Pull any 1 manga rare | Friend mood resets 1 step per perfect ship |
| **Lucky Streak** | Collect all full arts in a set | 10% chance of rarity upgrade on rip (rare → full art, full art → manga) |
| **Binder Master** | Collect every card in a set | Stream day extends 3 → 4 minutes |

Perks persist forever once unlocked and stack across content packs.

### 5.11 Twitch Chat Panel
A right-side panel showing fake chat messages from ~14 named viewers with assigned colors. The chat has multiple message pools:
- **Pre-stream pool** (used when offline): "anyone here yet?", "im so hyped", "let's gooo new pack day"
- **Idle live pool**: general banter while playing
- **Reaction pools** triggered by events:
  - Pack opening
  - Rare/full art/manga pulls (escalating intensity)
  - Sleeves and toploaders being applied
  - Perfect ships
  - Bad ships ("bro the rares were just LOOSE in the envelope")
  - Cardinal sins (rage)
  - Big earnings ("MONEY PRINTER GOES BRRRR")
  - System messages (purple, italic — "🔴 STREAM STARTED")
  - Hype messages (yellow background)
  - Angry messages (pink background)

Chat auto-scrolls and trims to last 50 messages.

### 5.12 Tab Visibility
Game keeps running when the browser tab is hidden. Pushes an "AFK?" chat message when focus is lost. Does not pause — players can intentionally let a stream play out.

---

## 6. UI Layout (Day Phase)

Four-column desktop grid (collapses to fewer columns at narrower widths):
- **Left:** Order queue (~280px)
- **Center:** Workspace (flexible, takes available space)
- **Right of center:** Stream stats (~240px) — wallet, orders done, rating, reset button
- **Far right:** Twitch chat (~280px)

**Header bar (full width):**
- Game title with neon glow
- Inventory pills: 📦 packs, 🛡 sleeves, 🔒 toploaders (each pulses when low/empty)
- Friend mood meter
- Stream clock (in-game time, 12:00 PM → 8:00 PM)
- Streamer handle and viewer count

**Workspace contents** (when an order is active):
- Customer name + order ID
- Pack value display (real-time green CRT readout, shows current pulled value)
- Pack row (one floating animated pack per remaining unopened pack)
- Cards tray (cards appear here as ripped, fan out left to right)
- Supply shelf below tray (sleeve + toploader items, draggable to cards)
- Big yellow "📦 PACK & SHIP 📦" button at the bottom

---

## 7. Visual & Audio Touches

### Animations the game must have
- Pack pulse/float idle animation
- Pack tearing (shake) → burst (scale + opacity) sequence
- Card flip on reveal (3D rotateY)
- Rare cards: persistent moving "holo" shine overlay
- Full art cards: rainbow hue-rotation glow
- Manga rare cards: multilayer glow + scale pulse + screen shake on reveal
- Floating "+$value" numbers from card to wallet
- Particle bursts on chase pulls (24 particles, radial)
- Cash burst confetti on perfect ships
- Receipt drops in from above with bounce
- 1-star receipts shake angrily
- Stat cards flash green when updated
- Wallet ticker animation (smooth count-up to new value)
- Coach mark spotlights (tutorial mode) with green glow pulse

### Sound (NOT in MVP — design space for later)
The HTML prototype intentionally has no sound. The Godot rebuild can add:
- Pack tear (foil rip)
- Card flip (paper whoosh)
- Chase pull sting (anime ding)
- Sleeve snap, toploader slide
- Cha-ching on earnings
- Sad trombone on cardinal sin
- Subtle ambient stream hum
- Chat blip (subtle, easy to make annoying — be careful)

Synthesized via Godot's AudioStreamGenerator or sourced from royalty-free libraries.

---

## 8. Tutorial System

A **forced scripted first day** runs the first time a player clicks PLAY. After completion, the game runs normally and the tutorial only re-launches if explicitly requested from the main menu.

### Tutorial structure
- 4 hardcoded orders with hardcoded pack contents (for predictable teaching moments)
- Coach marks (spotlit highlights with directional tooltip arrows) point at things in real-time
- Tutorial day ends when all 4 orders ship (no fixed timer during tutorial)
- Then walks through the night phase: shop → personal rip → binder → perks → start next day
- ~22 steps total
- "Skip Tutorial" link visible on every step with confirmation

### Tutorial scripted orders (Laundry Day Legends content)
1. **All commons** (1 pack) → teaches rip + ship without protection
2. **Common pack with one rare** (1 pack) → teaches dragging a sleeve onto rares
3. **Two packs, one with a full art** (2 packs) → teaches sleeve + toploader for chases
4. **Two packs but only one in inventory** (2 packs) → forces friend call, contains a manga rare → teaches both the friend mechanic and max protection

These should be content-pack-aware (the engine knows the active set has rares/fullarts/mangas) so future content packs can have analogous tutorials.

---

## 9. Save System

Local browser storage for the web build. Save key versioned (e.g. `rip_ship_save_v1`).

### Persisted state
- `wallet` (number)
- `ordersDone`, `totalRating` (for lifetime stats)
- `packInventory`, `sleeveInventory`, `toploaderInventory`
- `collection` (object: `{ cardId: count }`)
- `unlockedPerks` (array of perk IDs)
- `tutorialComplete` (boolean)
- `installedContentPacks` (array of pack IDs — Laundry Day Legends is the default)
- `activeContentPack` (which pack is currently loaded for play)

### Reset
A "reset progress" button in the stats panel with confirmation. Clears the save and starts fresh with the starter kit.

### Starter kit (Day 1)
- 5 packs
- 20 sleeves
- 5 toploaders
- $50 wallet

---

## 10. Content Pack #1: Laundry Day Legends

The launch DLC. Must reproduce the exact card set from the HTML prototype.

### Theme
Anime / manga warriors, but every character is an anthropomorphized laundry item. Tone is dramatic-but-silly. Cards have ATK/DEF stats, types (UNIT/SPELL/SUPPORT/BOSS/LEGEND/SPIRIT/DEITY/DUEL/FINALE), and italic flavor text.

### The 16 cards

**Commons (5)**
- Rookie Sock (UNIT, ATK 200 DEF 150) — *"Even alone, I shall not be paired with shame."*
- Soap Sprite (SPELL, ATK 100 DEF 100) — *"A bubbly apprentice mage."*
- Hanger Squire (UNIT, ATK 150 DEF 200) — *"Sworn to protect the closet kingdom."*
- Steam Iron Cadet (UNIT, ATK 300 DEF 100) — *"Hot-headed in every sense."*
- Basket Bearer (SUPPORT, ATK 100 DEF 300) — *"Carries a thousand t-shirts."*

**Rares (5)**
- Sock Ronin (UNIT, ATK 850 DEF 600) — *"His pair was lost in The Great Spin Cycle."*
- Detergent Sorceress (SPELL, ATK 700 DEF 850) — *"Channels the art of Stainbreaking."*
- Lint Trap Guardian (UNIT, ATK 600 DEF 1100) — *"Sealed within him are seven generations of secrets."*
- Clothespin Sentinel (UNIT, ATK 750 DEF 750) — *"His grip has never failed."*
- Dryer Sheet Spirit (SPELL, ATK 500 DEF 900) — *"They say she smells like memory."*

**Full Arts (4)**
- Tumblord, Spin Tyrant (BOSS, ATK 2400 DEF 2200) — *"None survive a full cycle."*
- The Lost Sock (LEGEND, ATK 9999 DEF 1) — *"Vanished in '07."*
- Kettle, Steam Spirit (SPIRIT, ATK 1800 DEF 1900) — *"The first whistle is a hymn."*
- Empress of Soft Touch (DEITY, ATK 2100 DEF 2500) — *"She wears a thousand fabrics."*

**Manga Rares (2 — the chases)**
- Sock Ronin: First Strike (DUEL, ATK 1900 DEF 1400) — *"My footstep was uneven."*
- Tumblord Final Form (FINALE, ATK 3500 DEF 3000) — *"The reading: 'WASH.' The meaning: 'END.'"*

### Card values (sell prices)
- Commons: $1–3
- Rares: $10–25
- Full Arts: $60–120
- Manga Rares: $280–450

### Art style for this content pack
The HTML prototype hand-builds every card as SVG using simple primitives (rects, paths, circles, text). The Godot version should reproduce this style — either as imported SVG, exported PNG sprites, or rebuilt with Godot's drawing primitives. The vibe is:
- Hand-drawn, slightly chunky shapes
- Pastel + neon palette
- Bold black outlines
- Each card has a unique "scene" — Sock Ronin holds a sword, Tumblord is a giant washing machine on a starburst background, etc.
- Manga rares are full-bleed with manga-style speed lines and dot-screen backgrounds

**Important:** the existing HTML prototype contains the complete SVG source for all 16 cards, including the framed/full-art/manga rendering functions (`framedSvg()`, `fullArtSvg()`, `mangaSvg()`). These can be ported directly.

---

## 11. Engine Build Order (suggested milestones)

The HTML prototype was built in ~12 small milestones, each one a working iteration. Recommended order for the Godot rebuild:

**M1 — Core Card System**
- Content pack loader (just load Laundry Day Legends from data files)
- Card data structures
- Render a card from data
- Pack opening with random contents

**M2 — Workspace + Day Loop**
- Order queue UI
- Accept order → ripping pack
- Sleeve/toploader application
- Ship → receipt → rating

**M3 — Stream Timer + Day End**
- 3-minute timer with in-game clock
- Order spawn loop
- Order expiry
- Day end summary

**M4 — Inventory & Night Phase**
- Pack inventory tracking
- Card shop in night phase
- Stock-aware ticket UI

**M5 — The Friend**
- Friend mood meter
- Emergency restock pricing
- Mood escalation + reset

**M6 — Personal Binder + Perks**
- Personal ripping at night
- Binder UI (locked silhouettes, count badges)
- 8 perks with unlock checks and effects

**M7 — Polish Pass**
- Start screen / main menu (with CRT intro)
- Tutorial system (scripted first run)
- How to Play modal
- Mobile block (or "best on desktop" message)
- Tab visibility AFK message

**M8 — Sound (optional)**
- Synthesized SFX or sourced library
- Music loop for stream / different loop for night

**M9 — Itch.io Release Prep**
- Build export config
- Page assets (screenshots, GIFs, blurb)
- Release

---

## 12. Open Design Questions

These are deliberately left open for discussion as the rebuild progresses:

- Should DLC content packs be selectable from the main menu, or unlock progressively as the player completes the previous one?
- Should perks be per-content-pack or global? (Global is simpler, per-pack is more replayable.)
- Should the binder show all installed content packs at once, or only the active one?
- Should there be a "challenge mode" with restrictions for replayability after collection completion?
- Should personal rips have a daily limit (so ripping doesn't trivialize collection completion)?

These should be revisited once the engine is working and the player can actually feel them.

---

## 13. Reference: The HTML Prototype

The HTML prototype is the canonical reference for "how does this feel." It contains:
- All 16 Laundry Day Legends cards as inline SVG art
- Working implementations of every mechanic listed above
- The exact CSS color variables, font stack, and visual identity
- All copy/text content (chat messages, customer review templates, system messages)
- The full pre-stream / live / reaction chat message pools
- The tutorial coach mark step definitions

When a question comes up about how something should look or feel, **open the prototype and look at it before writing code.** It saves time and avoids drift.

---

## 14. Out of Scope (for v1.0)

To keep the rebuild bounded, these are explicitly NOT in the first release:
- New content packs beyond Laundry Day Legends
- Multiplayer / leaderboards
- Mobile / touch support
- Steam release (the door is left open via Godot, but not built)
- Real Twitch integration
- User-uploadable card art
- Localization
- Achievements
- Cloud saves
- Microtransactions

---

## Appendix A: Visual Identity Quick Reference

```gdscript
# Drop these directly into Godot as a Theme resource or constants

const COLORS = {
    "ink": Color("#0f0f1e"),
    "paper": Color("#f4ede0"),
    "gold": Color("#d4a017"),
    "twitch": Color("#9146ff"),
    "neon_pink": Color("#ff2e93"),
    "neon_cyan": Color("#00f0ff"),
    "crt_green": Color("#39ff14"),
    "rare_glow": Color("#4ecdc4"),
    "fullart_glow": Color("#ffe66d"),
    "manga_glow": Color("#ff6b9d"),
}

# Fonts (download .ttf from Google Fonts and add to res://fonts/)
# Bungee-Regular.ttf
# VT323-Regular.ttf
# ZenMaruGothic-Medium.ttf, ZenMaruGothic-Bold.ttf, ZenMaruGothic-Black.ttf
# ShipporiMincho-SemiBold.ttf, ShipporiMincho-ExtraBold.ttf
```

---

## Appendix B: Content Pack File Structure (suggested)

```
res://content_packs/
  laundry_day_legends/
    manifest.json          # set name, theme overrides, card list
    cards/
      common_sock.json
      common_soap.json
      ...
      manga_tumblord.json
    art/
      common_sock.svg      # or .png
      ...
```

A `manifest.json` example:
```json
{
  "id": "laundry_day_legends",
  "name": "Laundry Day Legends",
  "version": "1.0",
  "description": "Anime warriors of the laundry room.",
  "card_count": 16,
  "rarity_distribution": {
    "common": 5,
    "rare": 5,
    "fullart": 4,
    "manga": 2
  },
  "theme_overrides": {},
  "cards": ["common_sock", "common_soap", ...]
}
```

---

*End of GDD. The HTML prototype is the source of truth — when in doubt, play it.*
