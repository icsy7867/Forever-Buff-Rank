# Glossary

- **Rank**: learned strength tier of a spell, not character level.
- **Spell ID**: numeric game identifier for a particular rank.
- **Aura instance ID**: identifier of a particular applied buff/debuff on one unit; not interchangeable with spell ID.
- **Side indicator**: independent icon and rank label next to a unit frame.
- **Overlay**: historical experimental rank text on existing Blizzard aura icons; removed from the active addon in v0.1.4.
- **Native slot**: Blizzard `CustomAuraContainerTemplate` slot, with an exact spell-ID filter and native visibility handling.
- **Secret value**: game-restricted value that addon code cannot inspect or compare; native UI can render it.
- **Unit token**: stable API string such as target, party1, raid4; the person represented can change.
- **Combat lockdown**: protection against certain UI changes during combat.
- **Own-only**: filters to buffs from the player (native PLAYER filter). A per-spell override may inherit a frame default, force own-only or select all casters.
- **Fixed rank strip**: reserves a distinct position for each rank rather than overlapping slots; empty gaps are expected.
- **Compact frames**: default Blizzard raid-style party or raid frames.
- **Preview**: synthetic sample icons used to test geometry, not aura detection.

- **Spell family**: stable catalog key representing all known ordinary ranks of one buff.
- **Slot plan**: deterministic list of exact spell IDs, rank labels, caster filters and positions prepared outside combat.
- **Compact by spell**: own-only ranks share one reserved position for each enabled family. Inactive families can leave gaps.
- **Catalog maximum**: highest rank listed in the bundled data, not necessarily the caster’s highest known rank.
- **Learned maximum**: highest exact rank confirmed by the local player’s spellbook; used only for own-only filters.
- **Wrap**: number of primary-axis positions before starting a secondary row or column.
- **Spell probe**: diagnostic of public static spell metadata, not live aura state.

- **Icon rows**: number of positions in each vertical column before starting another column. Zero selects legacy wrap; one creates a horizontal strip.
- **Class preset**: initial enabled spells for a character’s class, editable through My class defaults and Apply.
- **Character spell profile**: character-specific tracked spell preferences; visual frame settings remain shared.

- **Missing marker**: ordinary dim backing tile revealed when no configured native rank icon covers its reserved position. Absence does not establish cause or timing.
- **Cover rank**: rank at or below a configured threshold, highlighted statically for optional low-cost buff protection.
- **Early loss**: observed disappearance before the last readable expiry, only outside combat; may be cancellation, replacement or dispel. Not a combat dispel event.
- **Unit label**: token-derived S/T/F, party number or R-number beside a unit frame; not its screen order.

- **Reserved grid alignment**: position the static grid relative to the unit frame (First/Start/Center/End), not the set of currently active buffs.
- **Suppressed rank**: a rank deliberately excluded by the maximum-rank policy; missing alerts are disabled for that spell by default to avoid false absence.
- **Debounce**: coalesce closely spaced settings changes before rebuilding native slots.
- **Retry budget**: maximum automatic native creation attempts for a host and configuration; explicit refresh resets it.
