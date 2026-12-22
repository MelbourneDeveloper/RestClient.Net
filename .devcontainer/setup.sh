#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

installer_revision=ee83f9c42135205be4e0503bd472b6f99c9b7d51
installer_sha256=082f7685e156738a1b2e2ed8381a621870d4ce8e8c59278034556f05c186eb2e
sdk_channels=(10.0 9.0 8.0)

as_root() {
  if [ "$(id -u)" = 0 ]; then "$@"; else sudo -n "$@"; fi
}

has_sdk() {
  "$dotnet_root/dotnet" --list-sdks 2>/dev/null | cut -d' ' -f1 | cut -d. -f1,2 | grep -Fx "$1" >/dev/null
}

install_sdks() {
  local channel current_major
  local options=()
  local missing=()
  for channel in "${sdk_channels[@]}"; do
    has_sdk "$channel" || missing+=("$channel")
  done
  [ "${#missing[@]}" -gt 0 ] || return 0

  installer_dir=$(mktemp -d)
  trap 'rm -r -- "$installer_dir"' EXIT
  curl -fsSL --retry 3 "https://raw.githubusercontent.com/dotnet/install-scripts/$installer_revision/src/dotnet-install.sh" -o "$installer_dir/install.sh"
  printf '%s  %s\n' "$installer_sha256" "$installer_dir/install.sh" | sha256sum --check --quiet
  for channel in "${missing[@]}"; do
    current_major=$("$dotnet_root/dotnet" --list-sdks 2>/dev/null | tail -n 1 | cut -d. -f1 || true)
    options=(--channel "$channel" --install-dir "$dotnet_root")
    if [ "${current_major:-0}" -gt "${channel%%.*}" ]; then options+=(--skip-non-versioned-files); fi
    if [ -w "$dotnet_root" ]; then
      bash "$installer_dir/install.sh" "${options[@]}"
    else
      as_root bash "$installer_dir/install.sh" "${options[@]}"
    fi
  done
}

node --version
dotnet_root=/usr/local/share/dotnet
if dotnet_executable=$(command -v dotnet); then
  dotnet_root=$(dirname "$(readlink -f "$dotnet_executable")")
else
  as_root install -d "$dotnet_root"
fi
(install_sdks)
if [ -z "${dotnet_executable:-}" ]; then
  as_root ln -s "$dotnet_root/dotnet" /usr/local/bin/dotnet
fi
dotnet tool restore
python3 scripts/release.py pack-analyzer --output .artifacts/packages
dotnet restore RestClient.sln --source "$PWD/.artifacts/packages" --source https://api.nuget.org/v3/index.json
npm ci --prefix Website --no-audit --no-fund
