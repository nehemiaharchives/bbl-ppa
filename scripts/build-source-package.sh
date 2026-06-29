#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
package_root="$repo_root/bbl-2.0.0"
orig_tar="$repo_root/bbl_2.0.0.orig.tar.gz"

if [ ! -d "$package_root/debian" ]; then
  echo "missing Debian packaging directory: $package_root/debian" >&2
  exit 1
fi

for arch in amd64 arm64; do
  for rel in \
    "usr/bin/bbl" \
    "usr/lib/bbl/bin/bbl-search-common" \
    "usr/lib/bbl/packs/webus.zip" \
    "usr/share/bash-completion/completions/bbl" \
    "usr/share/fish/vendor_completions.d/bbl.fish" \
    "usr/share/zsh/vendor-completions/_bbl"; do
    if [ ! -f "$package_root/assets/$arch/$rel" ]; then
      echo "missing payload: $package_root/assets/$arch/$rel" >&2
      echo "run scripts/prepare-v2.0-payload.sh first" >&2
      exit 1
    fi
  done
done

tar --sort=name --owner=0 --group=0 --numeric-owner \
  --exclude='bbl-2.0.0/debian' \
  -czf "$orig_tar" \
  -C "$repo_root" \
  bbl-2.0.0

cd "$package_root"
dpkg-buildpackage -S -sa "$@"

echo
echo "Source upload is ready:"
echo "  $repo_root/bbl_2.0.0-1ppa2_source.changes"
