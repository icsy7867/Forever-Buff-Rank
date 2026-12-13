# Spell data provenance

Normal learnable rank tables, consulted December 12, 2026. Rank order is from the table, not ID ordering. Rejuvenation is unchanged from the in-game-tested 0.1.x implementation. Other IDs are database-verified, not live aura-confirmed. Alternate spells listed by the databases are not included unless the live applied aura is independently confirmed. Do not add NPC/item variants merely because the name matches.

- Rejuvenation: https://www.foreverdb.app/en/forever/spells/1058/rejuvenation
- Regrowth: https://www.foreverdb.app/en/forever/spells/8936/regrowth
- Mark of the Wild: https://www.foreverdb.app/en/forever/spells/1126/mark-of-the-wild
- Thorns: https://www.foreverdb.app/en/forever/spells/467/thorns
- Renew: https://www.foreverdb.app/en/forever/spells/23895/renew
- Power Word: Shield: https://www.foreverdb.app/en/forever/spells/17/power-word-shield
- Power Word: Fortitude: https://www.foreverdb.app/en/forever/spells/1244/power-word-fortitude
- Blessing of Might: https://www.foreverdb.app/en/forever/spells/19740/blessing-of-might
- Blessing of Wisdom: https://www.foreverdb.app/en/forever/spells/19742/blessing-of-wisdom
- Lightning Shield: https://www.foreverdb.app/en/forever/spells/324/lightning-shield
- Arcane Intellect: https://www.foreverdb.app/en/forever/spells/1460/arcane-intellect
- Mana Shield: https://www.foreverdb.app/en/forever/spells/1463/mana-shield
- Demon Armor: https://www.foreverdb.app/en/forever/spells/706/demon-armor
- Battle Shout: https://www.foreverdb.app/en/forever/spells/25289/battle-shout
- Aspect of the Hawk: https://www.foreverdb.app/en/forever/spells/13165/aspect-of-the-hawk
- Slice and Dice: https://www.foreverdb.app/en/forever/spells/5171/slice-and-dice

API investigation:
- https://wowaddons.gg/forever-api/C_Spell — GetSpellSubtext availability is uncertain across builds; GetSpellSkillLineAbilityRank may only apply to ranked skill-line abilities (including crafting). Neither is assumed to give arbitrary full buff chains.
- https://wowaddons.gg/forever-api/C_SpellBook — IsSpellKnown accepts exact spell ID and optional spell bank. The learned-max policy fails open if no exact known rank is confirmed.
- https://github.com/Gethe/wow-ui-source/tree/forever/Interface/AddOns/Blizzard_AuraContainer — native exact-ID slot rendering; do not inspect protected aura state to arrange icons.

## v0.2.1 defaults and new rank chain

- Riptide: https://www.foreverdb.app/en/forever/spells/1239242/riptide (ranks 408521, 1239242, 1239243; persistent HoT; in-game aura ID confirmation pending).
- https://www.wowhead.com/forever/guide/classes/druid/restoration/healer-leveling-tips — Rejuvenation and Regrowth are core persistent heals.
- https://www.wowhead.com/forever/guide/classes/priest/holy/rotation-cooldowns-pve-healer — ranked healing and shields; direct heals are not persistent indicators.
- https://mobalytics.gg/wow-forever/classes/priest-pvp-guide — low-rank buffs used as dispel protection.
- https://foreverchanges.pro/downrank-calculator — low-rank gear scaling penalty; downranking remains situational.
- Presets are addon UX recommendations, not a claim that all listed buffs should be downranked or that all non-default spells are useless.

## v0.3.0 visual research
- https://github.com/Hackblarvest/EverAuras — documents native aura rendering, missing-aura displays and the limitation that missing displays have no reliable removal animation start event. FBR uses independent ordinary backing textures, not secret geometry extraction or the other addon's implementation.
- https://wowforeverguides.com/addons/patterns — Forever Settings API support; register native canvas category with Settings.RegisterAddOnCategory.
- https://warcraft.wiki.gg/wiki/Creating_a_settings_menu — canvas registration patterns.
