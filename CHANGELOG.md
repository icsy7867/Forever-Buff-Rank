## 0.3.1 — Reliability, appearance and configuration

- Recover correctly bound existing focus, player, party, raid and target hosts after visibility changes; retain combat deferral for native changes.
- Bound initialization retries; explicit refresh recovery; cache plans, learned ranks, icons and early-loss lookup tables; five-second fallback refresh; debounce editor rebuilds; avoid inactive alert processing and eager preview allocation.
- Suppress misleading missing/early-loss alerts for hidden maximum ranks by default; suppress own-only self-buff markers on other units.
- Add independently configurable spacing, group alignment, rank offsets, missing styles, border thickness/opacity and unit label size/color/anchor/offsets.
- Add scrollable panels and spell list, numeric inputs, tooltips, frame copy/copy-to-all/reset, saved positions/tabs, Escape closing and global reset confirmation.
- Use ordinary labeled preview layers; cancel on combat, editor close, or 30-second timeout. Native aura visibility is not changed by previews.
- Add performance/error commands and regression coverage. Live client testing pending; native overlays/audio and protected frame reuse remain deferred.

## 0.3.0 — Visual notifications

- Optional per-frame missing-buff icons, color/opacity/X, combat-only mode and opt-in rank-strip markers.
- Static low-rank active border, rank threshold and optional unit-token labels for self, target, focus, party and raid.
- Optional short early-loss border using readable aura snapshots outside combat only; never claim confirmed purge/dispel. Clear state on restriction, combat or unit changes.
- Per-spell Alerts toggle; PvP class presets from existing catalog; all new visuals off by default.
- Registered standard Blizzard AddOns settings category with launchers to movable editors; added `/fbr alerts` and `/fbr alerttest`.
- Expanded regression tests; native layering and live combat still require client validation. Audio and confirmed purge-only notifications deferred.

## 0.2.1

- Class-aware defaults for Druid (Rejuvenation, Regrowth), Priest (Renew, Power Word: Shield), Shaman (Riptide); other classes opt in.
- Added Riptide ranks 1–3; 17 families, 114 IDs.
- Per-character spell selections, migration of custom v0.2.0 selections, and My class defaults draft action.
- Added independent Icon rows controls (column-major stacking); preserve legacy wrap geometry on upgrade where applicable.
- Native slot signature includes rows; no changes to aura filtering or combat guards.
- Expanded offline class/profile/migration/layout regression coverage. Live validation pending.

# Changelog

## 0.2.0

- Added a 16-family, 111-rank catalog spanning all nine classes, with only Rejuvenation enabled by default.
- Added class-grouped spell selection, per-spell caster override and catalog/learned maximum suppression, with draft/apply/cancel.
- Added compact own-only positions per family, all-caster rank strips, optional wrapping and multi-spell preview.
- Added per-frame text color and outline thickness presets.
- Preserved saved visual settings and side-only frame enablement; no native buff overlays restored.
- Added `/fbr spells`, `/fbr probe <id>`, spell list and slot counts to diagnostics.
- Added offline selection, native mock and UI mock regressions. Live client validation pending.
- Deferred gap-free active-aura compaction and automatic arbitrary spell discovery; documented limitations.

## 0.1.4 — Side indicators only
- Remove experimental native buff overlay module, diagnostics, settings choices and aura polling.
- Simplify per-frame display settings to Enabled/Disabled; migrate legacy Overlay and Both modes to Side without changing visual preferences or disabled frames.
- Keep native side indicator engine, spell data, frame discovery, preview and positioning unchanged.
- Preserve previous overlay experiment in the v0.1.3 release for future dev/beta work.
- Add saved-settings migration coverage to smoke tests and mocked event/command regression tests.

## 0.1.3 — Public icon texture fallback
- Match readable aura icon textures to visible native buff buttons when instance IDs are unavailable.
- Skip ambiguous matches and unavailable/secret aura texture data; never assume icon order.
- Report aura texture availability, readable icon textures, matches and ambiguity in `/fbr overlaycheck`, with runtime version.
- Add mocked overlay regression tests. Side indicator engine and saved settings unchanged. Native overlay still requires client validation.

## 0.1.2 — Version display fix
- Settings title now uses the shared runtime version rather than a hardcoded string.
- No changes to aura detection, overlays, or saved settings.

## 0.1.1 — Overlay diagnostics
- Added `/fbr overlaycheck` to distinguish public aura visibility, button identity access, rank matching and geometry failures.
- Hardened experimental overlay guards and made labels explicitly non-interactive.
- No changes to the side indicator engine or saved settings. Native overlays remain unverified.

## 0.1.0 — Initial experimental prototype
- Track 11 ordinary Rejuvenation ranks through native exact-ID aura slots.
- Target, party, raid, player and focus frame modes; independent visual settings.
- Experimental out-of-combat native buff overlays; hide on combat/restrictions.
- Preview, target-only preset, status, debug, refresh and reset commands.
- Modular source, installation/test guide, glossary, and maintainer notes.
