#!/usr/bin/env bash
set -euo pipefail

site_url=${1:-}
store_path=$(nix build 'path:./nix-config#packages.aarch64-linux.browser' --no-link --print-out-paths)
mkdir -p _build
staging=$(mktemp -d _build/.workshop.XXXXXXXX)
trap 'rm -rf -- "$staging"' EXIT
site_dir=$(cd "$staging" && pwd -P)
revision=${staging##*.}
cache_dir="cache/$revision"
key_dir="$site_dir/.signing"
mkdir -m 700 "$key_dir"

nix key generate-secret --key-name "chez-atelier-$revision" >"$key_dir/signing-key"
public_key=$(nix key convert-secret-to-public <"$key_dir/signing-key")
nix copy --to "file://$site_dir/$cache_dir?secret-key=$key_dir/signing-key&compression=zstd&write-nar-listing=true" "$store_path"
rm -rf -- "$key_dir"

python3 - "$store_path" "$site_dir" "${site_url%/}" "$cache_dir" "$public_key" <<'PY'
import html
import sys
from pathlib import Path
from urllib.parse import urlencode

store_path, site_dir, site_url, cache_dir, key = sys.argv[1:]
query = urlencode({
    "path": store_path,
    "cache": f"{site_url}/{cache_dir} {key}",
    "engine": "unkernel",
    "net": "off",
    "boot": "1",
    "run": "chez-atelier",
})
frontend = "https://trynix.dev" if site_url else ""
url = f"{frontend}/?{query}"
link = html.escape(url, quote=True)
Path(site_dir, "index.html").write_text(f"""<!doctype html>
<html lang="en">
<meta charset="utf-8">
<title>chez-ccamel · Browser workshop</title>
<meta http-equiv="refresh" content="0; url={link}">
<a href="{link}">Open the workshop in TryNix</a>
</html>
""", encoding="utf-8")
print(url)
PY

rm -rf -- _build/workshop
mv -- "$staging" _build/workshop
