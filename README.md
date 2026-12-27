# Roddy Tools (DaylightUI Plugin)

Boat and zeppelin timers, automatic restocking and party and raid indicators for WoW Forever.

[Download 4.7.0](https://github.com/skijk/RoddyTools/blob/downloads/RoddyTools-4.7.0.zip?raw=true) · [Release notes](https://github.com/skijk/RoddyTools/releases/tag/v4.7.0) · [Svenska](README.txt)

## Transport Timer

See estimated arrival times near docks and zeppelin towers. Click **Boarding** once aboard to track the rest of your trip.

Use `/roddy transport` to preview and move the timers. Adjust their size, detection range and boarding sound in settings.

## Auto Restock

Set a shopping list for each character with `/roddy stock`. When you visit a vendor, Roddy Tools buys what you need to reach your targets. Set a gold limit per visit or hold **Shift** to skip a purchase.

## Party and raid frames

- **Raid Indicators** distinguish your Renew and Prayer of Mending from other priests’ casts, including on pets.
- **Missing Buffs** shows the first missing buff on your priority list. Add custom buffs by spell ID and reorder them.
- **Threat Indicators** highlight who has aggro.
- **Debuff Tooltips** let you choose where the tooltip appears and how far below the icon it sits.

## Setup

Install DaylightUI and extract the RoddyTools folder into `_forever_/Interface/AddOns/`. Enable DaylightUI Unit Frames for group indicators. Type `/roddy` to open settings.

## My healer priest raid frames

This is the DaylightUI raid setup I use when healing on my priest. It replaces the raid layout and text settings in your active profile. Your player, target and party frames keep their settings.

1. **Back up Unit Frames first.** Run `/dui export`, keep **Unit Frames** selected and save the export string somewhere safe.
2. Open `/roddy` → **Raid Indicators** → **Raid layout preset**.
3. Click **Apply** next to **Roddy's Healer Priest** and confirm outside combat.

The preset is available in [4.7.1-test.2](https://github.com/skijk/RoddyTools/blob/downloads/RoddyTools-4.7.1-test.2.zip?raw=true).

## Example layouts

The arrows highlight Roddy Tools indicators. DaylightUI provides the role icons, debuff icons and debuff countdowns.

![Prayer of Mending and threat](docs/images/party.png)
![Renew, Prayer of Mending and missing Fortitude](docs/images/raid-detail.png)

Developed with help from OpenAI Codex.
