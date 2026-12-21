# Daybreak Launcher

A small Bash launcher for starting Elden Ring Nightreign through Mod Engine 3 (ME3) with the required Daybreak natives and package.

## Requirements

- Linux with Bash
- Mod Engine 3 CLI at `~/.local/bin/me3`, or set `ME3_BIN` to its path
- A Daybreak install directory containing the required files:

```text
DAYBREAK_DIR/
├── dll/
│   ├── ServerRedirector/cl_server_redirector.dll
│   ├── custom_drop_fxrs.dll
│   └── unlock_wwise_states_nr.dll
└── mod/
```

The launcher uses the three required natives listed in `daybreak.me3`; optional natives are intentionally omitted. The profile is included for reference and profile-based launches, but `launch_nightreign.sh` passes the natives, package, and settings directly to `me3 launch`.

## Usage

```bash
./launch_nightreign.sh "/path/to/Daybreak install"
```

The install directory can also be supplied through `DAYBREAK_DIR`:

```bash
DAYBREAK_DIR="/path/to/Daybreak install" ./launch_nightreign.sh
```

Optional launcher flags:

- `-m` enables MangoHud.
- `-g` runs ME3 through GameMode.
- `-e NAME=VALUE` exports an additional environment variable (repeatable).
- Arguments after `--` are passed directly to `me3 launch`.

For example:

```bash
./launch_nightreign.sh "/path/to/Daybreak install" -m -g -- --help
```

The script sets `WINEDLLOVERRIDES` for the Microsoft C++ runtime DLLs, and launches Nightreign with the savefile and online/Arxan settings from `daybreak.me3`.

## Files

- [`launch_nightreign.sh`](launch_nightreign.sh) — portable ME3 launcher
- [`daybreak.me3`](daybreak.me3) — ME3 profile/reference configuration
- [`unlock_wwise_states_nr.yaml`](unlock_wwise_states_nr.yaml) — Wwise-state configuration
