# FrameSort #

A simple WoW addon that sorts party/raid/arena frames and places you at the top/middle/bottom.

## Features ##

* Place your raid frame at the top, middle, or bottom.
* Sort the remaining frames by group/role/alphabetical.
* Works with Blizzard, Gladius, GladiusEx, sArena, ElvUI, and Cell.
* Automatically promote healers to leader in solo shuffle.
* Keybindings to target frames based on their visual position rather than their party number.
* Macro variables for @Healer, @EnemyHealer (from patch 12.1.5 it uses the enemy roles you mark), @Frame, and more.
* Add spacing between frames.

## Sorting ##

Order raid frames the way you like with your frame on top:

![Player at the top](https://raw.githubusercontent.com/Verubato/framesort/main/assets/Screenshots/3v3SortingTop.png)

Or on bottom:

![Player at the bottom](https://raw.githubusercontent.com/Verubato/framesort/main/assets/Screenshots/3v3SortingBottom.png)

The middle position is also supported.

## Spacing ##

Add spacing between frames:

![Party](https://raw.githubusercontent.com/Verubato/framesort/main/assets/Screenshots/PartySpacing.png)

![Battlegrounds](https://raw.githubusercontent.com/Verubato/framesort/main/assets/Screenshots/RaidSpacing.png)

## Targeting ##

Target frames based on their visual position:

![Keybindings](https://raw.githubusercontent.com/Verubato/framesort/main/assets/Screenshots/F1F5Keybindings.png)

## Example Macros ##

### Are you a ret paladin and your healer is feared/stunned? ###

```lua
#showtooltip
#FrameSort Healer
/cast [@healer] Blessing of Sanctuary
```

### Cast power infusion on your other DPS ###

```lua
#showtooltip
#FrameSort OtherDps
/cast [@otherdps,exists][] Power Infusion
```

### Death grip the healer without having to set focus ###

```lua
#FrameSort EnemyHealer
/cast [@enemyhealer] Death Grip
```

Note: from patch 12.1.5 onward Blizzard restricts GetArenaOpponentSpec, so FrameSort can't read enemy specs. Instead you mark each enemy as tank, healer, or dps in the enemy roles window. It opens at the start of each arena round when its popup option is on, and `/fs enemies` and its keybinding open it at any time. Outside an arena they open a preview with dummy enemies. Your marks restore EnemyHealer, EnemyDps, and the other enemy role variables, and they restore enemy frame sorting when the Enemy Arena toggle is on. The window hides its spec dropdown, because FrameSort only needs the role. It shows the dropdown when you tick "Also pick specs (for other addons)" at the bottom of the window, or when another addon asks for it with `FrameSortApi.v3.Enemy:RequestSpecPicker("AddonName")`, so that addon can read the specs through `FrameSortApi.v3.Enemy:GetAssignments()`. Tick "Close once every enemy has a role" at the bottom of the window to have it close as soon as every enemy is marked, for example after one click on the healer. It stays open while the spec dropdown is showing. Marks reset every round, and a mark made in combat applies once combat ends. EnemyFrame1, EnemyFrame2, and the other EnemyFrame variables still work, and follow arena order until the first mark.

### Target whatever the tank is targeting ###

```lua
#FrameSort Tank
/assist [@tank]
```

### Reaching the 255 macro limit? Use abbreviations ###

```lua
#FS F1 F2 F3
/cast [mod:ctrl,@a][mod:shift,@b][@c] Spell
```

### Variables ###

Refer to the Macro page FrameSort's settings page for a full list of supported variables.

## Xaryu Explains ##

[![Xaryu's Explanation on YouTube](https://i.ytimg.com/vi/2PiKjvT30cM/hqdefault.jpg)](https://www.youtube.com/watch?v=2PiKjvT30cM&t=212s)

## Install ##

The addon can be installed via:

* [CurseForge](https://www.curseforge.com/wow/addons/framesort)
* [Wago.io](https://addons.wago.io/addons/framesort)
* [WowUp](https://wowup.io/)
* [Manually](https://github.com/Verubato/framesort/releases/latest)

## Support ##

* [Discord](https://discord.gg/UruPTPHHxK)
* [GitHub](https://github.com/Verubato/framesort/issues)
