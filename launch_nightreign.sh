#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: launch_nightreign.sh [DAYBREAK_DIR] [-m] [-g] [-e NAME=VALUE]... [-- ME3_ARGS...]

DAYBREAK_DIR is the install root containing dll/ and mod/. Defaults to the
script's directory; it can also be set with DAYBREAK_DIR in the environment.
Optional DLLs are added as natives automatically when present in dll/.

Options:
  -m             Enable MangoHud
  -g             Launch through GameMode
  -e NAME=VALUE  Export an additional environment variable (repeatable)
  --             Pass remaining arguments directly to `me3 launch`

Add to Steam (Linux):
  1. In Steam, choose Games > Add a Non-Steam Game > Browse and select this script.
     If needed, add any program first, then set its Target to this script.
  2. Open the shortcut's Properties and set Launch Options to the quoted path
     of your Daybreak install root (the directory containing dll/ and mod/).
     Example: "/home/me/Games/Daybreak install" -m -g
  3. Set Start In to the folder containing this script. Leave Steam's Force
     compatibility-tool option off for this shortcut; ME3 handles game launch.
EOF
}

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
DAYBREAK_DIR="${DAYBREAK_DIR:-$SCRIPT_DIR}"

# Accept the install root as the first positional argument, before launcher flags.
if (($# > 0)) && [[ "$1" != -* && "$1" != "--" ]]; then
  DAYBREAK_DIR="$1"
  shift
fi

if ! DAYBREAK_DIR="$(cd -- "$DAYBREAK_DIR" 2>/dev/null && pwd -P)"; then
  printf 'Error: Daybreak directory does not exist: %s\n' "$DAYBREAK_DIR" >&2
  exit 2
fi

# Drop Steam's runtime environment so ME3 can start its own container.
unset LD_LIBRARY_PATH LD_PRELOAD
while IFS='=' read -r variable _; do
  case "$variable" in
    PRESSURE_VESSEL*|STEAM_LINUX_RUNTIME*|STEAM_RUNTIME*|SRT_*) unset "$variable" ;;
  esac
done < <(env)

prefix=()
while getopts ":hmg:e:" opt; do
  case "$opt" in
    h) usage; exit 0 ;;
    m) export MANGOHUD=1 ;;          # MangoHud Vulkan layer in Proton
    g) prefix+=(gamemoderun) ;;      # GameMode
    e) export "$OPTARG" ;;          # e.g. -e DXVK_ASYNC=1
    :) printf 'Error: option -%s requires an argument.\n' "$OPTARG" >&2; usage >&2; exit 2 ;;
    \?) printf 'Error: unknown option -%s.\n' "$OPTARG" >&2; usage >&2; exit 2 ;;
  esac
done
shift $((OPTIND - 1))
if (($# > 0)) && [[ "$1" == "--" ]]; then
  shift
fi
extra=("$@")

ME3_BIN="${ME3_BIN:-$HOME/.local/bin/me3}"
if [[ ! -x "$ME3_BIN" ]]; then
  printf 'Error: ME3 launcher is not executable: %s\n' "$ME3_BIN" >&2
  exit 2
fi

# Required natives and package from daybreak.me3; optional natives are added if installed.
NATIVE_SERVER_REDIRECTOR="$DAYBREAK_DIR/dll/ServerRedirector/cl_server_redirector.dll"
NATIVE_CUSTOM_DROP_FXRS="$DAYBREAK_DIR/dll/custom_drop_fxrs.dll"
NATIVE_UNLOCK_WWISE="$DAYBREAK_DIR/dll/unlock_wwise_states_nr.dll"
OPTIONAL_NATIVES=(
  "$DAYBREAK_DIR/dll/NightreignFPSFOV.dll"
  "$DAYBREAK_DIR/dll/UnlockTheFps.dll"
  "$DAYBREAK_DIR/dll/UltrawideFix.dll"
)
PACKAGE_DIR="$DAYBREAK_DIR/mod"

for native in \
  "$NATIVE_SERVER_REDIRECTOR" \
  "$NATIVE_CUSTOM_DROP_FXRS" \
  "$NATIVE_UNLOCK_WWISE"; do
  if [[ ! -f "$native" ]]; then
    printf 'Error: required native DLL not found: %s\n' "$native" >&2
    exit 2
  fi
done
if [[ ! -d "$PACKAGE_DIR" ]]; then
  printf 'Error: required package directory not found: %s\n' "$PACKAGE_DIR" >&2
  exit 2
fi

export WINEDLLOVERRIDES="msvcp140,msvcp140_1,vcruntime140,vcruntime140_1,concrt140=b"

command=(
  "$ME3_BIN" launch
  --native "$NATIVE_SERVER_REDIRECTOR"
  --native "$NATIVE_CUSTOM_DROP_FXRS"
  --native "$NATIVE_UNLOCK_WWISE"
)
for native in "${OPTIONAL_NATIVES[@]}"; do
  if [[ -f "$native" ]]; then
    command+=(--native "$native")
  fi
done
command+=(
  --package "$PACKAGE_DIR"
  -g nightreign
  --savefile "NR0000.db2"
  --online true
  --disable-arxan true
  "${extra[@]}"
)
if ((${#prefix[@]})); then
  command=("${prefix[@]}" "${command[@]}")
fi
exec "${command[@]}"
