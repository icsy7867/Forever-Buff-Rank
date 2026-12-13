# Maintainer guide

Read README.md, GLOSSARY.md, and CHANGELOG.md first. Update CHANGELOG.md for every code change; keep version in TOC/Core/README consistent on release; the settings title derives its version from A.version. Preserve the top-level ForeverBuffRanks folder when packaging. New spell keys must remain stable for SavedVariables migration.

## Module map
- `Core.lua`: shared addon namespace, error reporting, secret guards, saved settings and mode helpers.
- `Data/SpellRanks.lua`: verified normal rank-chain catalog, stable spell-family keys, spell icon lookup and ID-to-rank resolver. See `Data/SOURCES.md`.
- `Data/Selection.lua`: migration/defaults, per-spell caster filter and max policy, safe learned-rank lookup, deterministic slot plan and signature. `Plan(s, spells, learned)` returns static `{key,spell,id,rank,own,position}` slots and number of occupied positions; no aura queries.
- `Data/SpellProbe.lua`: read-only static client spell metadata diagnostic, outside combat only.
- `Frames/Registry.lua`: discover visible Blizzard unit frames and extract ordinary unit tokens; no aura reads.
- `Display/Layout.lua`: geometry, wrapping, rank colors/outlines and synthetic preview.
- `Engine/NativeSlots.lua`: one native container per discovered unit frame, preconfigured exact-ID rank slots from Selection.Plan. `Refresh(found)` runs out of combat; `CheckBindings()` checks only unit frame metadata. Do not query slot visibility or read secret data.
- `UI/SpellSettings.lua`: class-grouped spell editor; draft/apply/cancel.
- `UI/Settings.lua`: per-frame panel; saved settings update immediately, native changes deferred in combat.
- `Events.lua`: initialization, event routing, throttled refresh, slash commands and diagnostics.

`found` is a dictionary keyed by frame object with `{frame,unit,kind}`; `A.db[kind]` holds preferences. Never use a secret value as a table key or boolean. Do not infer secret aura presence from Lua widget state, intercept protected handlers, or alter Blizzard functions. Do not modify or inspect native AuraButtons after initialization when restricted. Do not use legacy UnitBuff/UnitAura. Do not implement active-only compaction by inspecting secret aura visibility. Own-only alternatives share a position; all-caster slots reserve one position per rank. Learned max must never be used to suppress other casters. Native buff overlays were removed in v0.1.4; preserve the working side-indicator engine. Any future overlay experiment belongs in a separate dev/beta branch, using v0.1.3 as historical reference. Re-test after every change with live client; mock tests cannot verify taint/secure API behavior. See README test matrix. `Tests/Smoke.lua` validates pure data/settings/layout and legacy mode migration with simple mocks. `Tests/Events.lua` exercises initialization, refresh, combat deferral and slash commands. `Tests/Selection.lua` covers slot uniqueness, policies, positions and migration; `Tests/Native.lua` and `Tests/UI.lua` mock the widget lifecycle and editor.


## v0.2.1
`Selection.Defaults()` returns a fresh class preset (locale-independent class token). `Selection.Init(db)` migrates the original global spell selection to the first character profile if customized; exact old default becomes a class preset. `Selection.Commit(db, spells)` replaces the active character selection and its profile; use it instead of assigning db.spells. `db.spellProfiles` is keyed by realm:name, `db.spells` is the active selection alias. Frame preferences remain shared. `Layout.PositionOffset` fills rows before columns when rows > 0; rows = 0 uses legacy wrap. Include rows in native slot signatures. `Tests/DefaultsRows.lua` covers presets, character isolation, migrations and geometry.
