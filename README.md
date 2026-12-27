# Roddy Tools (DaylightUI Plugin)

**Roddy Tools was developed with assistance from OpenAI Codex.**

A DaylightUI plugin for **WoW Forever** that tracks priest spells, missing buffs and threat on party and raid frames, and restocks supplies when you visit a vendor.

[Download RoddyTools 4.6.1](https://github.com/skijk/RoddyTools/blob/downloads/RoddyTools-4.6.1.zip?raw=true) · [Svensk guide](README.txt) · [All releases](https://github.com/skijk/RoddyTools/releases)

**Example setup.** The arrows highlight Roddy Tools indicators on DaylightUI frames. DaylightUI provides the role icons, debuff icons and countdowns. You can change the indicator colors, sizes and positions in your profile.

![Example party layout with Roddy Tools showing your Prayer of Mending on Lukion and a red aggro dot on Roddy](docs/images/party.png)

## Installation

1. Close WoW. Install DaylightUI and enable its Unit Frames module for party and raid indicators.
2. Extract **RoddyTools-4.6.1.zip** into `_forever_/Interface/AddOns/`. Check that the file is at `AddOns/RoddyTools/RoddyTools.toc` with no extra folder in between.
3. Enable Roddy Tools at character selection. In game, type `/roddy` or `/roddy stock` outside combat.

**Upgrading from RoddyRaidAuras?** Remove the old addon folder before launching the game. Keep your WTF folder. Roddy Tools uses the original DaylightUI profile key so your settings carry over.

## Party and raid indicators

**Renew on pets** and **Mending on pets** are separate switches under `/roddy` → **Display**. Both default to on. Enable the corresponding pet frames in DaylightUI. Your pet, party pets and raid pets use each spell’s caster colors and positions independently of player frame toggles.

Open **DaylightUI → Plugins → Roddy Tools** to adjust colors, positions and borders. Set **Black border** to 0 to hide it.

| Indicator | What it shows |
| --- | --- |
| Renew and Prayer of Mending | Separate markers for your casts and other priests’ casts. Disable overlapping DaylightUI markers if you see duplicates. |
| Missing buffs | One square for the first missing buff in your list. Fortitude (green) and Spirit (orange) are enabled by default. |
| Threat | A red aggro dot that works independently of DaylightUI’s aggro border. |

For debuff tooltips, enable **Debuff tooltip on hover** in DaylightUI and choose a position under **Display** in Roddy Tools. Party and raid frames share this setting. For **Below icon** and **Below left**, adjust **Debuff tooltip gap** from 0 to 160 (default 36). Locked icons update after combat.

![Raid frame showing green and yellow Renew markers, red Prayer of Mending and a green missing Fortitude indicator](docs/images/raid-detail.png)

In this example, the two upper-left squares distinguish your Renew (green) from another priest’s Renew (yellow). The red square shows another priest’s Prayer of Mending. The green square on the right shows that Fortitude is missing.

## Missing Buffs

Open **/roddy → Missing Buffs**. Enter a helpful aura’s spell ID in a **Custom** slot and click **Save** or press Enter. Check the displayed name. Matching uses the localized buff name and accepts any caster. Choose buffs you expect on everyone, since each enabled check applies to all visible group members.

- Use **Up** and **Down** to change priority. For example, move Spirit above Fortitude to show orange when both are missing.
- Toggle a check to pause it. **Clear** removes a custom spell. You can add four custom buffs per profile.
- Pick a color under **Indicator colors**. Click **Test** to preview it and click again to stop. Colors stay with their buffs when reordered.
- Hidden or unreadable aura data cannot confirm a missing buff.

## Auto Restock

Each character starts with an empty list and **Auto-buy off**. Open `/roddy stock`, click the item field and Shift-click an item or enter its ID. Enter the total you want in your bags and click **Add / set**. Save a spending limit in whole gold per visit (0 means unlimited), then enable **Auto-buy**.

With 7 items in your bags, a target of 20 and packs of 5, Roddy Tools buys two packs and stops at 17. Bank items do not count. The addon processes your list in order, skips extra-currency offers and stops if a purchase cannot be confirmed.

**Hold Shift when opening a vendor to skip that visit.** Purchases are disabled in combat. The spending limit covers Roddy Tools purchases only. Repairs and other addons can still spend gold.

## Commands and troubleshooting

Existing macros still work. `/rra` accepts the same commands as `/roddy`, and `/rstock` opens Auto Restock.

| Command | Action |
| --- | --- |
| `/roddy` · `/roddy stock` | Open indicator or shopping settings. |
| `/roddy test` · `/roddy mine` | Preview other priests’ casts or your own. |
| `/roddy fort` · `/roddy spirit` | Preview missing buffs. |
| `/roddy aggro` · `/roddy warn` | Preview threat signals. Enable warnings first for the warning preview. |
| `/roddy off` | End preview mode. |
| `/roddy all` | Enable party, raid and all four spell markers in the current profile outside combat. This changes saved settings. |
| `/roddy tips` | Show tooltip placement diagnostics, including anchor, gap and button count. |
| `/roddy tips reset` | Reapply your saved debuff tooltip placement without changing your profile. |
| `/roddy check` | Inspect live frames and spell filters. |

If a marker is missing, exit preview mode, target a buffed group member and run `/roddy check`. Clear your target and retry if no frame matches. An `on` filter is enabled. It does not confirm the buff is present. The client can hide buff and threat data.

When [reporting an issue](https://github.com/skijk/RoddyTools/issues), include your WoW and DaylightUI versions, group size, combat status and any relevant output from `/roddy check`.
