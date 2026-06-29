#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
upstream_root="${BBL_UPSTREAM_ROOT:-/home/joel/code/bbl-lucene/bbl}"
package_root="$repo_root/bbl-2.0.0"
assets_root="$package_root/assets"

amd64_deb="$upstream_root/build/distributions/bbl-v2.0-linux-amd64.deb"
arm64_cli="$upstream_root/build/bblInstallFixtures/linuxArm64/cli-core"
arm64_search="$upstream_root/build/bblInstallFixtures/linuxArm64/cli-search-common/bbl-search-common"

require_file() {
  if [ ! -f "$1" ]; then
    echo "missing required file: $1" >&2
    exit 1
  fi
}

require_file "$amd64_deb"
require_file "$arm64_cli/bbl"
require_file "$arm64_cli/webus.zip"
require_file "$arm64_cli/bbl.fish"
require_file "$arm64_cli/_bbl"
require_file "$arm64_search"

rm -rf "$assets_root"
mkdir -p "$assets_root/amd64" \
  "$assets_root/arm64/usr/bin" \
  "$assets_root/arm64/usr/lib/bbl/bin" \
  "$assets_root/arm64/usr/lib/bbl/packs"

tmpdir="$(mktemp -d)"
trap 'rm -rf "$tmpdir"' EXIT

dpkg-deb -x "$amd64_deb" "$tmpdir/amd64"
cp -a "$tmpdir/amd64/usr" "$assets_root/amd64/"

mkdir -p \
  "$assets_root/arm64/usr/share/bash-completion/completions" \
  "$assets_root/arm64/usr/share/fish/vendor_completions.d" \
  "$assets_root/arm64/usr/share/zsh/vendor-completions"

cp "$arm64_cli/bbl" "$assets_root/arm64/usr/bin/bbl"
cp "$arm64_search" "$assets_root/arm64/usr/lib/bbl/bin/bbl-search-common"
cp "$arm64_cli/webus.zip" "$assets_root/arm64/usr/lib/bbl/packs/webus.zip"
cp "$assets_root/amd64/usr/share/bash-completion/completions/bbl" \
  "$assets_root/arm64/usr/share/bash-completion/completions/bbl"
cp "$arm64_cli/bbl.fish" "$assets_root/arm64/usr/share/fish/vendor_completions.d/bbl.fish"
cp "$arm64_cli/_bbl" "$assets_root/arm64/usr/share/zsh/vendor-completions/_bbl"

chmod 0755 \
  "$assets_root/amd64/usr/bin/bbl" \
  "$assets_root/amd64/usr/lib/bbl/bin/bbl-search-common" \
  "$assets_root/arm64/usr/bin/bbl" \
  "$assets_root/arm64/usr/lib/bbl/bin/bbl-search-common"
chmod 0644 \
  "$assets_root/amd64/usr/lib/bbl/packs/webus.zip" \
  "$assets_root/amd64/usr/share/bash-completion/completions/bbl" \
  "$assets_root/amd64/usr/share/fish/vendor_completions.d/bbl.fish" \
  "$assets_root/amd64/usr/share/zsh/vendor-completions/_bbl" \
  "$assets_root/arm64/usr/lib/bbl/packs/webus.zip" \
  "$assets_root/arm64/usr/share/bash-completion/completions/bbl" \
  "$assets_root/arm64/usr/share/fish/vendor_completions.d/bbl.fish" \
  "$assets_root/arm64/usr/share/zsh/vendor-completions/_bbl"

required_payloads=(
  "$assets_root/amd64/usr/bin/bbl"
  "$assets_root/amd64/usr/lib/bbl/bin/bbl-search-common"
  "$assets_root/amd64/usr/lib/bbl/packs/webus.zip"
  "$assets_root/amd64/usr/share/bash-completion/completions/bbl"
  "$assets_root/amd64/usr/share/fish/vendor_completions.d/bbl.fish"
  "$assets_root/amd64/usr/share/zsh/vendor-completions/_bbl"
  "$assets_root/arm64/usr/bin/bbl"
  "$assets_root/arm64/usr/lib/bbl/bin/bbl-search-common"
  "$assets_root/arm64/usr/lib/bbl/packs/webus.zip"
  "$assets_root/arm64/usr/share/bash-completion/completions/bbl"
  "$assets_root/arm64/usr/share/fish/vendor_completions.d/bbl.fish"
  "$assets_root/arm64/usr/share/zsh/vendor-completions/_bbl"
)

for payload in "${required_payloads[@]}"; do
  require_file "$payload"
done

echo "Prepared v2.0 payloads under $assets_root"
echo
echo "Next commands:"
echo "  scripts/build-source-package.sh"
echo "  dput ppa:nehemiaharchives/bbl bbl_2.0.0-1ppa2_source.changes"
