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

This is the DaylightUI setup I use when healing raids on my priest. Copy the [profile string](docs/roddy-healer-priest.txt) and paste it into `/dui import`. Choose a new profile if you want to keep your current setup.

**Importing also changes regular unit frames.** DaylightUI exports the whole Unit Frames module, which includes raid frames as well as frames like player and target. The export also includes my Roddy Tools settings.

## Example layouts

The arrows highlight Roddy Tools indicators. DaylightUI provides the role icons, debuff icons and debuff countdowns.

![Prayer of Mending and threat](docs/images/party.png)
![Renew, Prayer of Mending and missing Fortitude](docs/images/raid-detail.png)

Developed with help from OpenAI Codex.
