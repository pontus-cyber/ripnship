# Quick Design Spec: Protection Drag Mechanic

> **Status**: Draft
> **Parent GDD**: RIP_AND_SHIP_GDD.md §5.4 (Protection)
> **Date**: 2026-04-10

## Change Summary

Evolves the protection system from simple click-to-apply into a **skill-based drag-and-slide mechanic** where careless handling risks damaging card edges, lowering card quality and value.

## Mechanic

- Player picks up a sleeve or toploader and **drags it over the card** to apply
- Movement speed and precision matter:
  - Too fast → risk of bending/damaging card edges
  - Too jerky / off-angle → risk of corner dings
  - Smooth, controlled slide → clean protection, card stays mint
- Damaged cards lose quality grade and sell value
- Quality grades: **Mint** (full value) → **Near Mint** (slight discount) → **Played** (significant discount) → **Damaged** (major discount)
- Visual feedback: card edge highlights green (safe) / yellow (risky) / red (damage) as you drag
- Haptic-style screen feedback (subtle shake on damage)

## Why This Matters

- Turns a checkbox into a **skill expression** — the core loop now has a dexterity element
- Creates tension: rushing through orders risks damage, but going too slow means fewer orders completed
- Ties directly into the rating system — damaged cards = unhappy customers
- Adds depth to the "cozy but stressful" tone the game is going for
- Higher rarity cards could be more fragile (manga rares require the most care)

## Design Questions (to resolve during implementation)

- Exact damage thresholds (speed, angle, distance from center)
- Whether damage is binary per-card or cumulative
- Whether perks can reduce damage risk (e.g., "Pro Sleeves" perk)
- Whether the Friend's emergency packs come with "rough handling" built in
- Card quality impact on earnings (percentage discounts per grade)

## Dependencies

- Protection System (parent)
- Economy (value discounts)
- Order Rating (factors into star calculation)
- Animation System (visual feedback on drag)
- Perks System (Pro Sleeves perk interaction)
