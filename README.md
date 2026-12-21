# Daybreak Launcher

A Bash launcher for starting Elden Ring Nightreign through Mod Engine 3 (ME3). The launcher passes ME3 the required natives and mod package directly; it does not depend on a `.me3` profile. Users provide their own mod files.

## Requirements

- Linux and Bash
- Steam with Nightreign installed
- Mod Engine 3 CLI at `~/.local/bin/me3` (or set `ME3_BIN` to its executable path)
- A Daybreak install directory containing the required natives and package:

```text
DAYBREAK_DIR/
├── dll/
│   ├── ServerRedirector/cl_server_redirector.dll
│   ├── custom_drop_fxrs.dll
│   └── unlock_wwise_states_nr.dll
└── mod/
```

The launcher checks that these three required DLLs and the `mod/` directory exist. It also adds these optional natives when their files are present; missing optional DLLs are skipped:

- `dll/NightreignFPSFOV.dll`
- `dll/UnlockTheFps.dll`
- `dll/UltrawideFix.dll`

No game, ME3, or mod binaries are included in this repository.

## Install ME3

Install ME3 using the official Linux installer from the [ME3 releases](https://github.com/garyttierney/me3/releases) page. The current release's command is:

```bash
curl --proto '=https' --tlsv1.2 -sSfL https://github.com/garyttierney/me3/releases/download/v0.13.0/installer.sh | sh
```

Check the releases page for the latest version and use its matching installer URL if the version changes.

## Install and run

Clone this repository, then run the script with the path to your Daybreak install root (the directory containing `dll/` and `mod/`):

```bash
git clone https://github.com/darkdevilxy/daybreak-launcher.git
cd daybreak-launcher
./launch_nightreign.sh "/path/to/Daybreak install"
```

The script uses these ME3 launch settings, matching the profile used to configure it:

- Game: `nightreign`
- Savefile: `NR0000.db2`
- Online: enabled
- Arxan: disabled
- Required and available optional DLLs passed as natives
- `mod/` passed as the package

It also exports this Wine DLL override:

```text
WINEDLLOVERRIDES=msvcp140,msvcp140_1,vcruntime140,vcruntime140_1,concrt140=b
```

You can set the install path through the environment instead:

```bash
DAYBREAK_DIR="/path/to/Daybreak install" ./launch_nightreign.sh
```

If ME3 is installed somewhere other than `~/.local/bin/me3`, specify it with `ME3_BIN`:

```bash
ME3_BIN="/path/to/me3" ./launch_nightreign.sh "/path/to/Daybreak install"
```

## Launcher options

```text
-m             Enable MangoHud
-g             Run ME3 through GameMode
-e NAME=VALUE  Export an additional environment variable (repeatable)
--             Pass remaining arguments directly to `me3 launch`
```

Example:

```bash
./launch_nightreign.sh "/path/to/Daybreak install" -m -g -e DXVK_ASYNC=1
```

Run `./launch_nightreign.sh -h` for usage and the Steam setup summary.

## SteamOS / Steam Deck

No Steam Deck-specific script changes are required. The launcher invokes ME3 at `~/.local/bin/me3` directly, so adding that directory to the shell `PATH` is not necessary.

1. Switch to **Desktop Mode** and install ME3 in Konsole using the command above. If the installer says ME3 is not on `PATH`, that is informational; this launcher uses its full path. See the [ME3 Steam Deck installation discussion](https://github.com/garyttierney/me3/issues/412).
2. In Steam, open **Nightreign → Properties → Compatibility** and select a Proton tool for the game (for example, Proton Experimental). ME3 uses the compatibility tool selected for Nightreign.
3. Add the launcher script to Steam as described below, then return to **Game Mode** and launch that shortcut.
4. If ME3 reports `unable to find installation of Proton runtime proton_8`, install **Proton 8.0** from Steam's Library **Tools** section. This is a known ME3 runtime lookup issue on some Deck setups; see [ME3 issue #730](https://github.com/garyttierney/me3/issues/730).

## Add it to Steam

1. In Steam, choose **Games → Add a Non-Steam Game → Browse** and select `launch_nightreign.sh`. If the file picker filters out shell scripts, add any program first and change its **Target** in the shortcut properties.
2. In the shortcut's **Properties → Shortcut** tab, set **Target** to the absolute path of `launch_nightreign.sh` and **Start In** to the directory containing the script.
3. Set **Launch Options** to the quoted path of your Daybreak install root. For example:

   ```text
   "/home/me/Games/Daybreak install"
   ```

   Add launcher flags after the path if desired, for example:

   ```text
   "/home/me/Games/Daybreak install" -m -g
   ```

4. Leave Steam's **Force the use of a specific compatibility tool** option disabled for this shortcut; ME3 handles launching Nightreign through its configured tool.
