# Roddy Tools (DaylightUI Plugin)

DaylightUI plugin for WoW Forever.

[Download 4.7.3](https://github.com/skijk/RoddyTools/releases/download/v4.7.3/RoddyTools-4.7.3.zip) · [Changelog](CHANGELOG.md)

## Transport Timer

See estimated arrival times near docks and zeppelin towers. Click **Boarding** once aboard to track the rest of your trip.

Use `/roddy transport` to preview and move the timers. Adjust their size, detection range and boarding sound in settings.

![Orgrimmar zeppelin timers showing an upcoming arrival and boarding](docs/images/transport-timer.png)

## Auto Restock

Set a per-character shopping list with `/roddy stock`. Enable auto-buy to restock at vendors. Set a gold limit per visit or hold **Shift** to skip a visit. The chat summary uses coin icons.

![Auto Restock shopping list showing 38 Morning Glory Dew in bags, a target of 40 and 2 missing](docs/images/auto-restock.png)

## Missing Buffs

Shows the first missing buff on your priority list. Add custom buffs by spell ID and reorder them.

![Missing Buffs priority list with Fortitude, Spirit and four custom spell slots](docs/images/missing-buffs.png)

## Party and raid frames

- **Raid Indicators** distinguish your Renew and Prayer of Mending from other priests' casts, including on pets. Raid frames show **DEAD** for dead or released players during combat.
- **Pet crowd control** shows a spell icon and cooldown for effects such as Polymorph on player, party and raid pet frames.
- **Threat Indicators** show aggro and a threat warning.
- **Debuff Tooltips** let you choose where the tooltip appears and how far below the icon it sits.

## GearScore and Target Range

- **GearScore** appears in DaylightUI player tooltips when equipment data is available. Use `/roddy gs` outside combat to show scores above raid names for 60 seconds. Run it again to hide them. Other players must be within inspect range to obtain a new score.
- **Target Range** shows movable distance text in yards or meters. Use `/roddy range` to choose a font, change text size or move it. When exact distance is unavailable, hostile targets can show an estimated range. A dash means no estimate is available.

## Setup

Install DaylightUI and extract the RoddyTools folder into `_forever_/Interface/AddOns/`. Enable DaylightUI Unit Frames for group indicators. Type `/roddy` to open settings.

## My healer priest raid frames

This is the DaylightUI raid setup I use when healing on my priest. It replaces the raid layout and text settings in your active profile. Your player, target and party frames keep their settings.

1. **Back up Unit Frames first.** Run `/dui export`, keep **Unit Frames** selected and save the export string somewhere safe.
2. Open `/roddy` → **Raid Indicators** → **Raid layout preset**.
3. Click **Apply** next to **Roddy's Healer Priest** and confirm outside combat.

## Example layouts

The arrows highlight Roddy Tools indicators. DaylightUI provides the role icons, debuff icons and debuff countdowns.

![Prayer of Mending and threat](docs/images/party.png)
![Renew, Prayer of Mending and missing Fortitude](docs/images/raid-detail.png)

GearScore formula credits are in [GearScore-NOTICE.txt](GearScore-NOTICE.txt).
