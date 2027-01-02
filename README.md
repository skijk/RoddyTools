# Roddy Tools (DaylightUI Plugin)

Party and raid indicators, GearScore, target distance, vendor restocking, and transport timers for WoW Forever.

[Download 4.7.6](https://github.com/skijk/RoddyTools/blob/downloads/RoddyTools-4.7.6.zip?raw=true) · [Changelog](CHANGELOG.md)

## Party, raid, and pet frames

- **Healing indicators** distinguish your **Renew** and **Prayer of Mending** from other priests' casts. Party and raid displays can be enabled separately. Renew and Mending also have separate pet toggles.
- **Raid deaths** show a **DEAD** label for dead or released players during combat, including on dimmed frames.
- **Pet crowd control** shows the spell icon and cooldown for effects such as Polymorph on your pet and on party and raid pets. The filter excludes ordinary debuffs.
- **Missing buffs** checks Fortitude, Divine Spirit, and up to four additional spells by ID. Enable and color each check separately, then reorder the list. If a player is missing several buffs, the square shows the color of the first missing buff on your list.
- **Threat indicators** have separate aggro and warning dots independent of DaylightUI's aggro border.
- **Debuff tooltips** have adjustable anchors and spacing on party and raid frames.

Customize indicator colors, sizes, borders, and positions in DaylightUI. Open **Raid Indicators** for the raid and party settings, and use **Test frame** at the top to preview your raid layout. The **Indicator key** labels the healing squares using your configured colors and explains the missing-buff square.

![Raid frames annotated with Renew, Prayer of Mending, and aggro indicators](docs/images/party.png)
![Renew, Prayer of Mending and missing Fortitude](docs/images/raid-detail.png)
![Missing Buffs priority list with Fortitude, Spirit and four custom spell slots](docs/images/missing-buffs.png)

## GearScore

Player tooltips show GearScore when equipment data is available. Run `/roddy gs` outside combat to show individual scores and the raid average for up to 60 seconds. In combat, individual scores disappear so debuffs stay visible. The last calculated average stays until the timer expires. New scores depend on inspect range and the game's response.

Under **Raid Indicators → GearScore**, place the average below the raid frames, to either side of Group 1, or in a draggable floating display. You can also hide it. The count shows how many players contributed a known score.

Set score colors for both raid frames and tooltips in the **GearScore colors** card on the same tab. Your raid score updates when you change equipment.

## Target Range

Use `/roddy range` to configure movable distance text in yards or meters. Follow the DaylightUI General font or pick a different font and size. Hostile targets can show a range estimate when exact distance is unavailable. A dash means no estimate is available.

## Auto Restock

Open **Quality of Life → Auto Restock** or use `/roddy stock` to set up a per-character shopping list. Add items by ID or Shift-click an item link, set target quantities, and enable items individually. Auto-buy is off by default. When enabled, it buys whole packs sold for gold up to your targets and spending limit. Hold **Shift** when opening a vendor to skip the visit. Optional chat summaries show costs with coin icons.

![Auto Restock shopping list](docs/images/auto-restock.png)

## Auction House Buy History

With DaylightUI's **Auction House** module enabled, hold **Alt** and hover over an item on **Buy** to see the lowest recorded price each day for the last 14 days.

## Player Buffs and Update Notices

Enable **Right-click to cancel player buffs** under **Quality of Life** to remove a buff on your player frame. The setting is off by default.

Roddy Tools shows one chat notice per login when someone in your group or guild is running a newer stable version with the update checker.

## Transport Timer

See estimated boat and zeppelin arrivals near docks and towers. Click **Boarding** when aboard to track the trip. Adjust the display size, detection range, position, and optional boarding sound. Use `/roddy transport` to preview and move the timers, or `/roddy transport reset` to reset their position.

![Orgrimmar zeppelin timers showing an upcoming arrival and boarding](docs/images/transport-timer.png)

## Setup

Install [DaylightUI](https://www.curseforge.com/wow/addons/daylightui) and extract the `RoddyTools` folder into `_forever_/Interface/AddOns/`. Enable DaylightUI **Unit Frames** for party, raid, and pet indicators. Type `/roddy` or open **DaylightUI → Plugins → Roddy Tools**.

If upgrading from **RoddyRaidAuras**, remove the old addon folder before installing. Existing DaylightUI profile settings carry over.

Open **Raid Indicators → Presets** to preview and apply **Roddy's Raid Frames**, **Roddy's Other Unit Frames**, or both. Each preset replaces its frame settings in the active DaylightUI profile. Back up **Unit Frames** with `/dui export` before applying and restore with `/dui import` if needed.

For troubleshooting, use `/roddy check` for indicators, `/roddy tips` for debuff tooltips, and `/roddy gs check` for GearScore inspections.

Created by Roddy with development assistance from OpenAI Codex. [GearScore credits](GearScore-NOTICE.txt) · [Report an issue](https://github.com/skijk/RoddyTools/issues)
