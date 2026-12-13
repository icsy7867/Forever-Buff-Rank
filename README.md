# Forever Buff Ranks 0.3.1

Standalone addon for WoW Forever interface 16001. No other addons required. Tracks 114 ordinary learnable rank IDs across 17 helpful spell families from all nine classes (not NPC/item copies). Rejuvenation side indicators were observed working in the earlier release, including on focus during combat. Expanded spell support and v0.3.1 still require live testing.

## What's new in 0.3.1

- Per-frame horizontal/vertical spacing, group alignment (First preserves the original behavior; Start/End align to the relevant unit frame edge, Center centers the reserved grid), rank text X/Y offsets, independent unit labels, configurable border thickness and missing border opacity. Legacy spacing migrates to both axes.
- Missing icon styles: Legacy, Desaturated, Dimmed, Cross, Border, Tint. Legacy respects the existing X preference; the others have their own presentation. Missing icons and early-loss alerts are suppressed for intentionally hidden maximum ranks by default; opt in to override. Own-only self-buff missing icons (e.g., Mana Shield) are shown only on self or a publicly confirmed self alias; unknown identity fails closed. All-caster self-buff tracking remains possible on other units.
- Settings editors have scrollable controls, direct numeric input (Enter to commit), tooltips, saved window position and tab, Escape close, frame copy/copy-to-all and individual frame reset. Copy preserves destination enablement. Global reset asks for confirmation in the client. The class spell list automatically grows to accommodate more catalog entries.
- Frame visibility recovery checks the last bound token on all existing hosts, including party/raid/focus. New/reassigned hosts still defer native reconfiguration until after combat. Native previews are no longer hidden; synthetic preview layers are created on demand, and cannot be started during combat.
- Event-triggered refresh with a five-second fallback, cached slot plans and learned ranks, cached successful spell textures, cached early-loss ID maps, active-host alert updates, no-op setting detection and coalesced editor changes. `/fbr perf` reports counters, not measured memory or FPS. Failed native initialization is retried at most twice automatically with backoff, and `/fbr refresh` permits explicit recovery.
- In-game validation is still required. No new spell IDs, native overlays, confirmed purge alerts, or audio were added. Native style changes can still allocate new containers; there is no unsafe protected-widget reuse or active-only packing.

## Installation

Extract `ForeverBuffRanks.zip` into `World of Warcraft/_forever_/Interface/AddOns/` (use your actual Forever client directory). The resulting path must be `Interface/AddOns/ForeverBuffRanks/ForeverBuffRanks.toc`. Enable the addon in the character selection AddOns list. If the client reports an interface mismatch, check `/dump select(4, GetBuildInfo())` and enable Load out of date AddOns only if appropriate. When upgrading from an earlier version, replace the entire addon folder (not the SavedVariables files); this removes obsolete files. Run `/reload` after replacing files.

## Defaults and settings

`/fbr` opens settings. Target, party and raid default to side indicators; player and focus are disabled. Per frame enable or disable rank indicators (`side` or `off` via slash commands). Existing Overlay and Both settings migrate to enabled side indicators; disabled frames and visual settings are preserved. Configure anchor, size, rank font, corner, offsets, opacity, spacing, own-only and cooldown swipe. The default is your buffs only, with one compact position per selected spell. All-caster mode uses distinct rank positions to prevent different ranks overlapping; optional fixed rank strip also works for own-only. Settings are deferred during combat. Set rank color (white, gold, green, cyan, red), normal/thick/no outline, and Icon rows (1–20). Rows fill vertically before starting the next column; 1 gives a horizontal strip, 2 stacks the first two positions. Rows = 0 retains legacy wrap behavior. The legacy wrap setting is ignored unless rows = 0. Upward growth is used on TOP anchors; LEFT columns grow leftward. Existing nonzero wrap or TOP/BOTTOM layouts retain legacy mode on upgrade.

| Command | Action |
|---|---|
| `/fbr` | Open settings |
| `/fbr alerts` | Open visual notification settings |
| `/fbr alerttest` | Toggle missing-buff preview on eligible configured frames |
| `/fbr spells` | Open class-grouped spell selection |
| `/fbr probe 774` | Inspect optional static client rank metadata outside combat; diagnostic only |
| `/fbr test` | Toggle synthetic preview (one sample rank per enabled family) on visible side-enabled frames, outside combat |
| `/fbr status` | Report discovered frame units, configured modes, native slot creation and errors |
| `/fbr perf` | Report active/configured slots, session creation/retirement counts, retries and cached plan builds |
| `/fbr errors` | Show recorded initialization and API errors |
| `/fbr targetonly` | Enable only target side indicators |
| `/fbr target side` | Enable target indicators |
| `/fbr target off` | Disable target indicators |
| `/fbr party side` | Enable party side indicators |
| `/fbr raid side` | Enable raid side indicators |
| `/fbr refresh` | Request layout refresh, invalidate plan cache, and reset failed-host retry budgets |
| `/fbr debug` | Toggle refresh logging (verbose) |
| `/fbr reset` | Reset settings |

## Spell selection

Open `/fbr`, then Choose tracked spells, or use `/fbr spells`. Select the class tab and check the desired buffs. Click the caster filter and maximum rank buttons to cycle values. Changes are staged until Apply; Cancel or closing the panel discards the draft. Spell selection is per character, shared by all enabled frame types. Frame appearance and default caster filter remain account-wide and independent per frame type. New characters and untouched v0.2.0 defaults use the current class preset: Druid: Rejuvenation and Regrowth; Priest: Renew and Power Word: Shield; Shaman: Riptide; others: none. Existing customized global selections are carried into the first character logged in after upgrade; other characters receive their own presets. A selection exactly matching the old default is treated as untouched (explicitly identical choices cannot be distinguished). My class defaults stages the current character preset; Apply commits and Cancel discards it. Reset restores global frame settings and the active character spell preset without clearing other character profiles. All other spells are opt-in. You can disable every spell; this hides all indicators.

Caster filter: Frame default inherits the per-frame My buffs default checkbox; My buffs forces HELPFUL|PLAYER; All casters uses HELPFUL. Maximum rank: Show all ranks, Hide learned max (only when the caster filter is own-only and the player's spellbook confirms an exact known rank), or Hide catalog max (highest listed rank irrespective of character level). If learned rank cannot be verified, nothing is suppressed. Never assume another caster's highest learned rank. Training new spells causes a refresh outside combat.

| Class | Spell families |
|---|---|
| Druid | Rejuvenation (11), Regrowth (9), Mark of the Wild (7), Thorns (6) |
| Priest | Renew (10), Power Word: Shield (10), Power Word: Fortitude (6) |
| Paladin | Blessing of Might (7), Blessing of Wisdom (6) |
| Shaman | Lightning Shield (7), Riptide (3) |
| Mage | Arcane Intellect (5), Mana Shield (6) |
| Warlock | Demon Armor (5) |
| Warrior | Battle Shout (7) |
| Hunter | Aspect of the Hawk (7) |
| Rogue | Slice and Dice (2) |

Compact by spell: one preconfigured position per own-only spell, with its alternative ranks sharing that position. In all-caster mode each rank has its own position. Positions are assigned only to selected families and unsuppressed ranks; inactive spells still reserve space. Rows help avoid very wide strips; all-caster and fixed-rank-strip modes still reserve separate positions per rank, so the two-row example assumes compact own-only mode. A gap-free row of active-only buffs is not implemented because it would require another native layout mechanism that retains static labels without reading protected aura state. Selecting all 114 ranks for every raid frame may be expensive and is untested; start with 2–4 spells. For the same rank from several casters, the native slot displays at most one aura, not a separate indicator for each caster.

## Visual notifications (0.3.0)

Open **Esc → Options → AddOns → Forever Buff Ranks**. The registered page opens the movable Frame appearance, Tracked spells, and Visual notifications editors. The existing editors are retained so they can be moved away from the actual unit frames for live preview; slash commands still work. If the Settings API is unavailable, use `/fbr` or `/fbr alerts`.

All new visual features are off by default; frame appearance and spell selections migrate unchanged. Choose Player, Target, Focus, Party or Raid in Visual notifications. Rank indicators must also be enabled on that frame type. The Alerts checkbox in `/fbr spells` independently excludes a selected spell from notification visuals; it remains a normal rank indicator. The PvP defaults button stages a class preset with existing low-cost protective buff candidates (Druid adds Mark of the Wild and Thorns; other classes vary). Apply commits the preset. This does not automatically select a rank or cast spells, and the preset is not a verified list of optimal dispel-cover spells for every class.

- Missing icon: dim, desaturated spell icon with configurable opacity, color and optional X. Built behind the native active icon; the active icon obscures it while present. No Lua reads of native visibility. A missing icon indicates absence of a tracked rank/family, including before first cast, natural expiration, cancellation and dispel. It is not proof of purge. Optionally display only during combat. Compact own-only positions are recommended; all-caster/fixed-rank-strip markers are disabled by default to prevent dozens of empty rank markers, and can be explicitly enabled.
- Low-rank active border: configurable color and highest highlighted rank (1–3), on the existing native button. Static styling, not a removal notification.
- Unit labels: optional S (self), T (target), F (focus), party 1–4 or R1–R40, based on actual unit tokens, not visual ordering. The label has independent size, color, anchor and offsets. Identical units may appear on multiple frame types; visuals are intentionally local to each frame.
- Early-loss border: optional brief colored outline for a previously seen buff that disappears more than one second before the last readable expiration. Only outside combat and when all relevant aura fields and unit GUID are readable. A normal expiration is not a loss; changing target, roster, restricted data or entering combat clears history. This is not a confirmed dispel (manual cancellation and rank replacement in fixed strips may look similar). No combat-log interception or hidden-state inspection. Configurable duration 1–5 seconds.
- `/fbr alerttest` draws a clearly labeled synthetic missing preview above native indicators without changing native visibility. Normal `/fbr test` previews active ranks. Both stop on combat entry, on closing the frame/alert editor, after 30 seconds, or when toggled off. No sound feature in this release.

Missing markers are drawn only for eligible, living friendly units; if the client restricts eligibility checks they are suppressed. Auras that cannot be filtered by the native engine, out-of-range updates, hidden maximum ranks and other native visibility restrictions can make an indicator appear absent. The in-game layer ordering and combat behavior are unverified. Do not interpret the indicator as an authoritative event log. Settings changes are applied outside combat.

### Visual test matrix

1. Enable target/player/focus/party rank indicators as desired; enable Missing icon and unit labels on those tabs. Verify normal live Rejuvenation/Regrowth covers the matching marker; expiration reveals it again.
2. Enable two rows; confirm markers and live icons align. Change color, opacity, X and low-rank threshold. Uncheck Alerts on one spell and confirm only that spell loses the additional visuals.
3. Test a friendly target and focus, then an enemy, dead unit and no target. Verify markers never remain on an invalid unit. Test normal and raid-style party frames, including the self frame; labels follow unit tokens.
4. In combat, compare natural expiration, enemy Purge/Dispel Magic, manual cancellation and rank replacement. Missing icon should show whenever the tracked aura is absent. No timed early-loss border should appear in combat.
5. Outside combat, enable Early-loss border; manually cancel a buff with several seconds remaining and verify a brief outline. Let another expire normally; no outline. Switch targets, and verify no stale alert. Test a hidden maximum rank; its absence marker tracks only displayed ranks.
6. Open the normal AddOns settings entry and each editor. Test changes while in combat (deferred native reconfiguration). Report `/fbr status` and Lua errors with build and frame style.

## First test

1. Log in out of combat; target yourself or a friendly player and use `/fbr test`. Confirm rank 3 preview appears next to target. Turn preview off with `/fbr test` again.
2. Cast Rejuvenation ranks 1, 2, 3 etc. Confirm the displayed number matches. Wait for expiration and verify disappearance. Test lower rank after higher expires (the game may reject overwriting stronger effects).
3. Enter combat while targeting an ally; repeat. Switch to another friendly target during combat. Native slot visibility is owned by the game. No Lua inspection of secret aura data is performed.
4. Join a party out of combat; test normal and raid-style party frames. Join raid and test grouped and combined layouts. Change settings outside combat. Test another druid with own-only disabled (fixed rank positions).
5. Open `/fbr spells`, confirm Rejuvenation and Regrowth are enabled and apply. Cast Rejuvenation and Regrowth on the same unit; confirm both icons have correct ranks, occupy distinct positions, and disappear on expiration. Set Icon rows to 2; confirm icons stack vertically. Try per-spell source override, legacy wrap, color, outline, and both maximum policies. Try enabling Renew or another class spell and use All casters on a friendly party member; report any missing indicators.
6. Test `/reload` during combat and group changes during combat. New or reassigned frames are deferred until combat ends; target token remains stable. Capture `/fbr status` and any Lua errors (`/console scriptErrors 1`). Report game build, frame style, spell rank and whether combat was active.

## Limitations

The native path uses a `CustomAuraContainerTemplate` with one exact spell-ID slot per configured unsuppressed rank per visible unit (20 for Druid, 20 for Priest, 3 for Shaman by default; other classes have none). The native engine controls assignment, visibility, and cooldown; static rank labels are attached in `initializeFrame`. It does not try to read secret aura state. The engine restricts exact matching for hostile helpful auras and other disallowed cases. If slot creation fails, status reports the error and up to two automatic retries are attempted outside combat; `/fbr refresh` resets the retry budget. There is no unsafe combat fallback. Frame discovery is limited to default UI. No automated spell casts or clicks. Native slot creation, actual rank IDs applied as aura IDs, button layering, compact raid discovery and taint behavior need client testing. Catalog IDs are normal learnable spell IDs from ForeverDB; some actual applied aura IDs may differ or be aliases. Do not automatically include alternate copies without in-game confirmation. The `/fbr probe` command checks static client spell metadata; this is not a general spell-chain discovery API or aura detector. API availability differs by build. Full automatic discovery, hostile debuffs and active-only gap-free packing are deferred. Slot instances are rebuilt on signature-changing visual or spell selection changes; editor changes are coalesced for 0.6 seconds. Position/opacity changes reuse native containers when the signature is unchanged. Old containers are hidden and detached, not destroyed (WoW does not destroy frames). Avoid changing many settings repeatedly for long sessions. No localization of the settings UI in this prototype.

## References

- https://github.com/Gethe/wow-ui-source/tree/forever/Interface/AddOns/Blizzard_AuraContainer (slot API, candidate filters, button initialization)
- https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_UnitFrame/Shared/PartyFrame.lua (party frame pool)
- https://github.com/Hackblarvest/EverAuras (independent precedent for native aura rendering)
- https://www.foreverdb.app/en/forever/spells/2090/rejuvenation (rank mapping)

## Development

Native buff overlays are removed from this release. The previous v0.1.3 archive retains the experimental implementation for future dev/beta work. No overlay code is loaded or shipped here. Run `texlua Tests/Smoke.lua`, `texlua Tests/Events.lua`, `texlua Tests/Selection.lua`, `texlua Tests/Native.lua`, `texlua Tests/UI.lua`, `texlua Tests/DefaultsRows.lua`, `texlua Tests/Alerts.lua`, and `texlua Tests/Options.lua` from the addon root for offline regression tests. These do not simulate client secret values, taint, rendering or live frame restrictions. See `Data/SOURCES.md` for catalog provenance.
