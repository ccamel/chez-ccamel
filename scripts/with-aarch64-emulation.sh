#!/usr/bin/env bash
# Run a command that builds aarch64-linux derivations.
#
# Hosts that cannot run aarch64 natively get a temporary binfmt registration of
# a static qemu-user, removed when the command ends. Nothing is written to the
# host configuration, but the registration needs sudo.
set -euo pipefail

binfmt=/proc/sys/fs/binfmt_misc
name=chez-aarch64
# ELF header of an aarch64 executable, as the kernel prints it in binfmt entries.
magic=7f454c460201010000000000000000000200b700

if [ "$(uname -m)" = aarch64 ]; then
  exec "$@"
fi

export NIX_CONFIG="${NIX_CONFIG:+$NIX_CONFIG$'\n'}extra-platforms = aarch64-linux"
if grep -qsx "magic $magic" "$binfmt"/*; then
  exec "$@"
fi

[ -e "$binfmt/register" ] || {
  echo "binfmt_misc is not mounted; cannot emulate aarch64-linux" >&2
  exit 1
}

qemu=$(nix build --no-link --print-out-paths --inputs-from ./nix-config nixpkgs#pkgsStatic.qemu-user)/bin/qemu-aarch64

elf_magic='\x7fELF\x02\x01\x01\x00\x00\x00\x00\x00\x00\x00\x00\x00\x02\x00\xb7\x00'
elf_mask='\xff\xff\xff\xff\xff\xff\xff\x00\x00\x00\x00\x00\x00\x00\x00\x00\xfe\xff\xff\xff'
# The F flag opens the interpreter now, so builds in the Nix sandbox can still use it.
printf '%s' ":$name:M::$elf_magic:$elf_mask:$qemu:F" | sudo tee "$binfmt/register" >/dev/null

cleanup() {
  printf '%s\n' -1 | sudo tee "$binfmt/$name" >/dev/null
}
trap cleanup EXIT
trap 'exit 1' HUP INT TERM

"$@"
