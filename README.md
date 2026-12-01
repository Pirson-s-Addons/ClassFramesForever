<p align="center"><b>English</b> · <a href="README.es.md">Español</a></p>

# Class Frames Forever

Class colors on the unit, party and raid frames of **WoW Forever**: frame border and portrait ring, level circle, name and health bar, each one on or off for every frame.

## What it does

Blizzard's frames are gold and green for everybody. **Class Frames Forever** paints them with the class color of each character, so you can tell at a glance who is who.

| Frame | Border and ring | Level | Name | Health bar |
|---|---|---|---|---|
| Player, target, focus | ✓ | ✓ | ✓ | ✓ |
| Pet / minion (your class color) | ✓ | | ✓ | ✓ |
| Target of target, target of focus | ✓ | | ✓ | ✓ |
| Party | ✓ | | ✓ | ✓ |
| Raid and raid-style party | | | ✓ | ✓ |

## Features

- Per frame: turn the coloring on or off, and choose which parts get the class color.
- NPCs keep Blizzard's look, or get their reaction color (red hostile, yellow neutral, green friendly) if you want.
- Health bar with your own color, per frame, from the game's color picker.
- Raid frames: only party and raid frames are touched, never the nameplates. Offline players keep Blizzard's gray.
- Everything goes back to Blizzard's look when you turn a part off, no reload needed.
- Settings live in the game's own **Options → AddOns** panel.

## Usage

- `/cff` opens the settings.
- **Options → AddOns → Class Frames Forever → General**: pick a frame and choose what is colored.

## Installation

1. Download the zip from the [latest release](https://github.com/Pirson-s-Addons/ClassFramesForever/releases/latest).
2. Extract the `ClassFramesForever` folder into `World of Warcraft/_forever_/Interface/AddOns/`.
3. Restart WoW and enable the addon.

## Notes

- With **Health Bar Text Forever** installed too, its "Class-colored health bar" option turns off: the bar is painted by Class Frames Forever.
- Addons that replace Blizzard's frames (BetterBlizzFrames, ClassicUI Forever, ElvUI...) draw their own frames, so the color does not show on them.
- In WoW Forever some unit data can be secret for addons; when the class of a unit comes secret, that frame keeps Blizzard's look.

<br/>

<p align="center"><a href="https://github.com/Pirson-s-Addons"><img src="https://raw.githubusercontent.com/Pirson-s-Addons/.github/main/profile/assets/readme-footer-en.svg" width="100%" alt="Part of Pirson's Addons. See all addons."/></a></p>
