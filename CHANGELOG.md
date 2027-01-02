# Changelog

## 4.7.6

- Add separate raid and other unit frame presets with previews, backup instructions, and two-click confirmation. Apply either or both to the active profile.
- Redesigned the Roddy Tools settings for easier navigation. Raid settings now share one page under **Raid Indicators**, and **Auto Restock** is under **Quality of Life**.
- Add optional right-click cancellation for buffs on the player frame under **Quality of Life**.
- Show a chat notice when a group or guild member running the update checker has a newer stable version.

## 4.7.5

- Show raid average GearScore for players with known scores. Place it next to Group 1, below the raid frames, or in a movable floating display.
- Keep the last raid average visible in combat until the timer expires. Hide individual scores during combat so debuffs stay visible.
- Add DaylightUI's **Test frame** toggle to Raid Indicators, Missing Buffs, and Threat Indicators. Explain the indicator squares in **Indicator key**.
- Hold **Alt** over an item on DaylightUI's Auction House **Buy** tab to see 14 days of recorded daily low prices.

## 4.7.4

- Color GearScore by configurable thresholds on raid frames and in player tooltips.
- Show raid scores sooner after inspection and recalculate your own score when you swap gear.

## 4.7.3

- Show **DEAD** on raid frames during combat, including on dimmed frames.
- Show crowd control icons and cooldowns on pet frames.
- Add movable target distance in yards or meters with DaylightUI font settings.
- Show GearScore in player tooltips and on raid frames for 60 seconds with `/roddy gs`.
- Use coin icons in Auto Restock chat summaries.

## 4.7.2

- Add a **DEAD** label to raid frames for dead or released players.

## 4.7.1

- Add Roddy's Healer Priest preset under Raid Indicators. It updates the active DaylightUI profile's raid layout and text.
- Remind players to back up Unit Frames with `/dui export` before applying the preset.

## 4.7.0

- Show estimated boat and zeppelin times near docks and towers. Click **Boarding** to track the trip.
- Move the timer with `/roddy transport` and adjust its scale, range, and boarding sound in settings.

## 4.6.2

- Track Renew on pet frames separately from Prayer of Mending.
- Preserve debuff tooltip placement more reliably after a reload or group change.

## 4.6.1

- Show Prayer of Mending on enabled DaylightUI pet, party pet, and raid pet frames.
- Add **Mending on pets**, enabled by default, using your My Mending and Other Mending styles independently of player frame settings.

## 4.6.0

- Use DaylightUI controls and fonts in Auto Restock. Show item icons and separate counts, and preserve existing character lists.
- Track up to four custom spell IDs alongside Fortitude and Spirit. Reorder buff priorities, pause individual checks, and preview their colors.
- Add help tooltips across Roddy Tools settings.

## 4.5.3

- Open settings with `/roddy` and Auto Restock with `/roddy stock`. Existing subcommands and the `/rra` and `/rstock` aliases still work.

## 4.5.2

- Adjust the gap for **Below icon** and **Below left** debuff tooltips and inspect placement with `/rra tips`.
- Include the 4.5.1 fix for protected `UnitIsUnit` results during buff updates and `/rra check`.

## 4.5.0

- Track your own and other priests' Renew and Prayer of Mending separately.
- Show missing Fortitude or Spirit and an independent aggro dot on group frames.
- Adjust indicator borders and debuff tooltip placement for party and raid frames.
- Restock whole packs with a per-character shopping list and a spending limit per vendor visit. Hold Shift when opening a vendor to skip auto-buy.
