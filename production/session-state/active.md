# Active Session State

<!-- STATUS -->
Epic: Project Setup
Feature: Engine & Systems Setup
Task: Systems index complete, moving to architecture
<!-- /STATUS -->

## Current Progress

- [x] Clone repo and copy source files (GDD + HTML prototype)
- [x] Install GitHub CLI
- [x] `/setup-engine` — Godot 4.6, GDScript, Web + Desktop
- [x] `/map-systems` — 25 systems identified, prioritized, dependencies mapped
- [x] `/create-architecture` — Godot scene tree, autoloads, data flow, API boundaries
- [x] Godot project skeleton created (project.godot + all 10 autoloads)
- [x] Content pack data files (manifest.json + 16 card JSONs)
- [x] Chat data extracted from prototype (chat_data.json)
- [x] Protection drag mechanic quick spec written
- [ ] GitHub authentication (waiting on user to run `gh auth login`)
- [ ] Download Google Fonts (Bungee, VT323, Zen Maru Gothic, Shippori Mincho)
- [ ] Download/generate card art (16 PNGs + pack/sleeve/toploader art)
- [ ] Build first playable scene (main_menu.tscn or day_phase.tscn)
- [ ] CRT scanline shader

## Key Files Modified

- `CLAUDE.md` — Technology stack configured for Godot 4.6 + GDScript
- `.claude/docs/technical-preferences.md` — Full preferences populated
- `design/gdd/RIP_AND_SHIP_GDD.md` — Master GDD (copied from Desktop)
- `design/gdd/systems-index.md` — 25 systems, dependency map, design order
- `prototypes/html-prototype/balance1_rip_ship.html` — Source of truth for game feel

## Key Decisions

- Engine: Godot 4.6 with GDScript
- Platforms: Web (itch.io) + Desktop
- Renderer: Compatibility (required for Web export)
- Review mode: lean (no director gates)
- Content architecture: Engine/Content Pack split per GDD §2

## Open Questions

- GitHub auth pending — user needs to run `gh auth login`
