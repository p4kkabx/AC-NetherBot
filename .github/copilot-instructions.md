# NetherBot - Copilot Instructions

**Project**: NetherBot addon for World of Warcraft WOTLK 3.3.5a (TrinityCore/AzerothCore NPCBot integration)
**Language**: Lua | **Framework**: WoW API 3.3.5a (Interface 30300)

## Architecture

### Core Components
- **netherbot.lua** - Main addon logic, UI frames, slash commands
- **locale.lua** - Internationalization (i18n) system
- **locale/*.lua** - Language files (zhCN, zhTW, itIT, grGR, frFR)
- **NetherBot.toc** - Addon manifest (Interface version, dependencies, file load order)

### Key Patterns

#### Localization
```lua
-- In locale.lua
NetherBot.InitLocale()  -- Query system locale and load translations
local i18n = NetherBot.I18n  -- Get translator function

-- Use: i18n("key") returns translated string or fallback
```

#### Saved Variables
- **NetherbotDB** - Root SavedVariables table (persisted between sessions)
- Auto-loaded by WoW after addon initialization

#### Random Class Spawn System
The addon includes an automatic bot spawning system that:
1. **Listens** to `.npcbot lookup <classid> 1` responses via `CHAT_MSG_SAY` events (UNSPAWNED_ONLY flag)
2. **Parses** available bot IDs from the server response (only unspawned bots)
3. **Selects** one ID randomly
4. **Spawns** the bot immediately with `.npcbot spawn <random_id>`

Usage: Click any class button in the Lookup window → Auto-spawns random bot of that class

**Key Components:**
- `spawnSystem` - Main handler with methods: `startLookup()`, `spawnRandomBot()`, `cleanup()`
- `spawnEventFrame` - Monitors `CHAT_MSG_SAY` events (registered/unregistered dynamically)
- Timeout: 5 seconds per lookup (prevents hanging if server doesn't respond)
- UNSPAWNED_ONLY flag ensures only available bots are returned (safer, conflict-free)

#### UI Frames
- **NetherbotFrame** - Main window (movable, z-order backdrop)
- **NetherbotAdminFrame** - Admin panel (initially hidden)
- **NetherbotLookupFrame** - Class selection and spawn dialog
- Standard WoW CreateFrame with Backdrop templates for styling

## Development Conventions

### Naming
- Global frame names: `Netherbot<ComponentName>Frame` (e.g., `NetherbotAdminFrame`)
- Local variables: lowercase camelCase
- Button names: `Netherbot<Action>Button`

### UI Development
1. Create frame with `CreateFrame("Frame", frameName, UIParent)`
2. Set size/position with `:SetSize()`, `:SetPoint()`
3. Apply backdrop for styling (tile texture, borders, insets)
4. Register for mouse events: `:EnableMouse(true)`, `:RegisterForClicks()`

### Localization
- All UI text must use `i18n("string")` for multi-language support
- Add translations to locale files as needed
- Return value defaults to original text if locale missing

## Build & Test

### Testing in WoW
1. Copy addon folder to `World of Warcraft/Interface/Addons/NetherBot/`
2. Enable addon in game: `/addons` menu or modify SavedVariables in WTF
3. Type `/netherbot show` or `/netherbot hide` to test

### Slash Commands
- `/netherbot show` - Display UI
- `/netherbot hide` - Hide UI
- Implemented via `SlashCmdList["NETHERBOT"]`

## Common Pitfalls
- **Locale not initialized**: Call `NetherBot.InitLocale()` before using `i18n()`
- **Missing translations**: Always provide fallback text in i18n() call
- **Frame positioning**: Use `:SetPoint()` with proper anchor references
- **Mouse events**: Ensure `:EnableMouse(true)` before registering click handlers
- **Spawn system timeout**: If lookup responses are not being parsed, check the server response format matches the ID extraction regex
- **Event listener cleanup**: Always call `spawnSystem:cleanup()` to unregister events and prevent memory leaks

## Related Documentation
- [WoW Lua API Reference](https://www.townlong-yak.com/framexml/live/GlobalFunctions.lua) (3.3.5a compatible)
- [README.md](./README.md) - Feature overview and installation

## Changelog

### 2026-05-12
- ✨ **Implemented Random Class Spawn System**
  - Auto-spawn random bot from selected class
  - Monitors `.npcbot lookup` responses and parses bot IDs
  - 5 second timeout with auto-cleanup
  - Branch: `feature/random-class-spawn` (Commit: 4854ca3)
