This is a mod for Balatro that hooks into the Lua code to add event logging so that we can summarize the game to JSON on win/loss.

`run_schema.json` should be kept up-to-date with the format of the JSON logs we create.

The Balatro source code is at /home/lynn/.local/share/Steam/steamapps/common/Balatro if you need it.

Some of the Lua code is in `lovely/*.toml` (which has metadata for where to patch it into the game). For example, `shop_recording.lua` functions (`record_purchase`, `record_sale`, `record_reroll`) are called by patches in `lovely/shop.toml`.

## Data Structure

The run data follows a phase-based structure matching the actual game flow:
- Each ante contains an array of phases
- Phases alternate: shop → small blind → shop → big blind → shop → boss blind
- Ante 1 starts with small blind (no initial shop)

Phase types:
- **Shop phases**: `{type='shop', events=[], joker_events=[]}`
- **Blind phases**: `{type='blind', blind='bl_small', hands=[], joker_events=[]}`

## Hook Methods

The mod uses two different hooking approaches:

1. **Lovely patches** (`lovely/*.toml`): Inject code at specific locations in Balatro's source
   - Used for: shop events, hand recording, run resets
   - Example: `lovely/shop.toml` patches purchase/sale/reroll functions

2. **Function wrapping** (`history/joker_events.lua`): Intercept entire function calls
   - Used for: joker add/remove events via `CardArea:emplace()` and `CardArea:remove_card()`
   - Catches ALL joker changes: shop purchases, Riff Raff, Madness, Invisible Joker, etc.
