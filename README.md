<div align="center">
  <img src="https://github.com/LukeZGD/DDLC-LOVE/raw/ddlclove/logo.png"/>
  <h1>DDLC-LOVE optimized for PSP-1000</h1>
  <h3>Will you write the way into her heart?</h3>
</div>

- **DDLC-LOVE-PSP-1000** is a Doki Doki Literature Club port programmed in Lua for the **PSP-1000** *obviously*
- **This port is unofficial and is not affiliated with Team Salvato. Please support the official game. You can download Doki Doki Literature Club at: https://ddlc.moe**
- **For the full experience of the game on the PC, Switch, and other consoles, please support Team Salvato and buy Doki Doki Literature Club Plus! Get the official console versions at: https://ddlc.plus**

## Notes:
- DDLC-LOVE is not compatible with any existing mods and translations. Also, DDLC-LOVE is a port of the free base game only. Content from DDLC Plus will not be ported over to DDLC-LOVE. If you want DDLC Plus content, please support Team Salvato and buy the game from the official platforms.
- This fork is made especially only for PSP-1000, but it's still crashing because of low ram, so it's barely optimized to run on 1000.

## Usage:
- **PSP** - Download the `.zip` for the PSP version, and extract the folder with `EBOOT.PBP` to your memory stick at `ms0:/PSP/GAME/`. You can now run DDLC-LOVE from the XMB

## Locations of save files:
- You can reset the save data and start over by deleting the save file folder. This is also mentioned in the help menu ingame.

| Platform | Location                            |
|----------|-------------------------------------|
| PSP      | ms0:/PSP/GAME/DDLC-LOVE/savedata/   |


## Building:
- For v1.2.1 and newer, game assets are to be extracted from the latest release
- Game assets from the [DDLC-LOVE-Assets](https://github.com/LukeZGD/DDLC-LOVE-Assets) repo are only to be used for v1.2.0 and older
- For all Sony devices, [LOVE-WrapLua](https://github.com/LukeZGD/LOVE-WrapLua) is also required beside the game folder (`index.lua`, `script.lua`, and the `LOVE-WrapLua` folder). See the contents of the Vita, PSP, and PS3 versions for the directory tree (`.vpk` and `.zip` releases)

### Credits:
- [LovePotion](https://github.com/TurtleP/LovePotion) by TurtleP is used for the Switch and 3DS versions
- [lpp-vita](https://github.com/Rinnegatamante/lpp-vita/) by Rinnegatamante is used for the PS Vita version
- [OneLua](http://onelua.x10.mx/) by OneLua Team is used for the PSP version
- [Lua Player PS3](https://store.brewology.com/ahomebrew.php?brewid=212) by 3141card is used for the PS3 version
- [Spanish translation](https://tradusquare.es/ficha.php?ddlc) by GlowTranslations
