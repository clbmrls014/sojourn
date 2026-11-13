# Sojourn — JRPG Game Plan

A turn-based RPG built in Love2D, inspired by classic JRPGs (Final Fantasy, Dragon Quest).

---

# Phase 1 — Proof of Core Loop (MVP)

**Goal:** Walk around a tile map, trigger a battle, fight one round, return to the overworld. Nothing else.

This phase proves the two hardest architectural seams: scene hand-off and state round-trip. Everything built here is the permanent skeleton; later phases add flesh.

## What ships in this phase

- Tile map rendered on screen, player moves around it
- Collision so the player can't walk through walls
- Step-counter triggers a battle after N steps in a grass/dungeon zone
- Scene switches to a combat screen, overworld state is frozen
- Combat: one hero vs. one enemy, Fight command only, basic damage formula
- Turn alternates hero → enemy until one side reaches 0 HP
- Victory or defeat ends the battle and returns to the overworld at the same position
- No sprites required — colored rectangles and text are fine for this phase

## Project structure (MVP subset)

```
sojourn/
├── main.lua
├── conf.lua
└── src/
    ├── scenes/
    │   ├── scene_manager.lua   -- switch(scene), current scene only (no stack yet)
    │   ├── overworld.lua
    │   └── combat.lua
    ├── overworld/
    │   ├── map.lua             -- hardcoded tile grid or STI; collision layer
    │   ├── player.lua          -- tile movement, step counter
    │   └── encounter.lua       -- rolls encounter, calls scene_manager.switch
    ├── combat/
    │   ├── battle.lua          -- phase state machine + turn loop
    │   ├── actor.lua           -- shared HP/ATK/DEF fields
    │   └── hero.lua / enemy.lua
    ├── data/
    │   ├── heroes.lua          -- one hero entry
    │   └── enemies.lua         -- one enemy entry
    ├── ui/
    │   ├── window.lua          -- bordered box (rectangle + outline, no 9-slice yet)
    │   └── menu_list.lua       -- up/down cursor, confirm/cancel
    └── systems/
        └── input.lua           -- named action → key mapping
```

## Scene manager (MVP)

Single active scene only. No stack. Three calls:

```lua
SceneManager.switch(scene)  -- replace current, call :load() on new scene
SceneManager.update(dt)
SceneManager.draw()
```

When switching overworld → combat, the overworld scene passes a snapshot table:

```lua
{ map_id, player_tile_x, player_tile_y, step_count, enemy_id }
```

Combat receives the enemy to spawn and holds the snapshot. On exit it calls
`SceneManager.switch(Overworld)` and passes the snapshot back so the overworld
restores exactly where it was.

## Overworld (MVP)

- Tile grid, 32×32 px tiles. Hardcoded map array is fine (no Tiled required yet).
- Layers: `ground` (walkable), `wall` (blocks movement).
- Player moves one tile per keypress; no animation tween needed.
- A simple camera centers on the player (offset draw, clamped to map bounds).
- After every step on a `grass` tile, roll: `math.random() < encounter_rate`. On success, freeze input and call `encounter.trigger()`.

## Combat (MVP)

```
phase: "player_input" | "hero_act" | "enemy_act" | "result"
```

Turn sequence each round:
1. Show command menu (`[ Fight ]` only).
2. Player confirms → resolve hero attack → check enemy HP.
3. If enemy alive → enemy attacks hero → check hero HP.
4. Repeat until one side is dead.

Damage formula:
```
damage = max(1, attacker.atk * 2 - defender.def + math.random(-2, 2))
```

End conditions:
- Enemy HP ≤ 0 → phase = "result", show "Victory!" for 1.5s, return to overworld.
- Hero HP ≤ 0 → phase = "result", show "Defeated..." for 1.5s, return to overworld
  (no game-over screen yet — just restore hero to full HP and resume).

## Combat UI (MVP)

Two boxes drawn each frame:

```
┌─────────────────────┐    ┌───────────────────┐
│ Slime               │    │ Hero   HP: 45/50  │
│ HP: 18              │    │                   │
└─────────────────────┘    └───────────────────┘

           ┌──────────────┐
           │ > Fight      │
           └──────────────┘
```

All rectangles + `love.graphics.print`. No sprite assets.

## Data tables (MVP)

```lua
-- heroes.lua
return {
  hero = { name = "Hero", hp = 50, mp = 0, atk = 12, def = 6, spd = 8 }
}

-- enemies.lua
return {
  slime = { name = "Slime", hp = 18, atk = 5, def = 3, spd = 4,
            encounter_rate = 0.08 }
}
```

## Input (MVP)

```lua
-- systems/input.lua
local keys = {
  up = "up", down = "down", left = "left", right = "right",
  confirm = "z", cancel = "x",
}
```

`input.pressed(action)` returns true the frame a key went down.

## Acceptance criteria

- [ ] Game launches without errors
- [ ] Player moves on the tile map, blocked by walls
- [ ] After walking several steps a battle starts
- [ ] Command menu appears, player can select Fight
- [ ] Attacks alternate until HP reaches zero
- [ ] Game returns to overworld at the same tile position
- [ ] Hero HP is visible; it carries over between battles (depletes across fights)

---

# Phase 2 — Full Overworld

_Unlocks after Phase 1 acceptance criteria are all checked._

- STI (Simple Tiled Implementation) replaces the hardcoded map
- Tiled map with `ground`, `decor`, `collision`, and `objects` layers
- Smooth tile-to-tile movement tween (lerp over ~0.1s)
- Camera with pixel-perfect sub-tile clamping
- Warp tiles / doorways that switch between maps
- NPC entities with interaction dialogue (message_box with typewriter)
- `encounter.lua` reads encounter rate and enemy table from the map's object layer
- Scene manager upgraded to a proper push/pop stack (menus overlay the world)

---

# Phase 3 — Full Combat

_Unlocks after Phase 2._

- Party of up to 4 heroes; enemy groups of 1–6
- Speed-sorted turn queue refilled each round
- Command menu: `Fight`, `Magic`, `Item`, `Flee`
- Magic: ability submenu → target select, MP cost, elemental multipliers (×0.5 / ×2.0)
- Item: consumable use from inventory
- Flee: success chance based on party vs. enemy Speed average
- Status effects: `poison`, `sleep`, `silence`, `blind` (turn-count flags on actor)
- Enemy AI: weighted action table (physical, ability, buff)
- Victory flow: EXP + gold award, level-up check, loot screen
- Defeat flow: game-over screen with "Load last save" option
- Scripted encounters via Tiled object trigger zones

---

# Phase 4 — Content & Progression

_Unlocks after Phase 3._

- Level-up stat table per hero (flat values per level, no RNG growth)
- Ability unlock at certain levels
- Inventory management screen
- Gold economy: shops in towns (buy/sell items)
- Inn rest (full HP/MP restore for gold)
- Multiple maps connected by warp tiles
- Story flag system (boolean table) gating NPC dialogue and events

---

# Phase 5 — Polish

_Unlocks after Phase 4._

- Sprite sheets for all actors (idle, walk, attack, hurt, death) via anim8
- Screen transitions: fade-to-black, white flash on encounter
- Background battle scenes (parallax or static art)
- Music (overworld theme, battle theme, victory fanfare) via love.audio
- SFX (step, sword hit, spell, menu blip)
- Save / load system (`love.filesystem`, Lua table serialization)
- Main menu scene
- Gamepad support

---

# Full Project Structure (target)

```
sojourn/
├── main.lua
├── conf.lua
├── src/
│   ├── scenes/
│   │   ├── scene_manager.lua
│   │   ├── overworld.lua
│   │   ├── combat.lua
│   │   └── menu.lua
│   ├── overworld/
│   │   ├── map.lua
│   │   ├── player.lua
│   │   ├── npc.lua
│   │   └── encounter.lua
│   ├── combat/
│   │   ├── battle.lua
│   │   ├── actor.lua
│   │   ├── hero.lua
│   │   ├── enemy.lua
│   │   ├── ability.lua
│   │   └── loot.lua
│   ├── data/
│   │   ├── heroes.lua
│   │   ├── enemies.lua
│   │   ├── abilities.lua
│   │   ├── items.lua
│   │   └── maps.lua
│   ├── ui/
│   │   ├── window.lua
│   │   ├── menu_list.lua
│   │   ├── hud.lua
│   │   ├── message_box.lua
│   │   └── battle_ui.lua
│   ├── systems/
│   │   ├── input.lua
│   │   ├── camera.lua
│   │   ├── tween.lua
│   │   └── save.lua
│   └── lib/
│       ├── sti.lua
│       └── anim8.lua
├── assets/
│   ├── sprites/
│   ├── tilesets/
│   ├── maps/
│   ├── music/
│   └── sfx/
└── PLAN.md
```

---

# Dependencies

| Library | Purpose | Phase needed |
|---|---|---|
| STI (Simple Tiled Implementation) | Tiled map loading | 2 |
| anim8 | Sprite sheet animation | 5 |
| flux (optional) | Tweening | 2 |

Vendored into `src/lib/` — no package manager required.
