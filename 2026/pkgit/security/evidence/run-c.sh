#!/bin/bash
# PK-C retry with the force flag placed before the command. No network, throwaway homes.
P=/tmp/pkgit-audit
SRC=/path/to/pkgit

newhome() {
  H=$(mktemp -d $P/home.XXXXXX)
  mkdir -p "$H/.config/pkgit" "$H/.local/bin" "$H/work"
  cp "$SRC/config/init.lua" "$H/.config/pkgit/init.lua"
  mkdir -p "$H/.local/share/pkgit/alpha/HEAD" "$H/.local/share/pkgit/beta/HEAD" "$H/.local/share/other-app"
  echo data > "$H/.local/share/pkgit/alpha/HEAD/file"; echo data > "$H/.local/share/pkgit/beta/HEAD/file"
  echo keep > "$H/.local/share/other-app/file"
  export HOME=$H; unset XDG_CONFIG_HOME; cd "$H/work"
}
left() { (cd "$H/.local" && find share -type f 2>/dev/null | sort | tr '\n' ' '); }

echo "===== PK-C: forced install with an unusual URL ending ====="
for url in 'https://example.invalid/user/repo/' 'https://example.invalid/user/..' 'https://example.invalid/user/repo'; do
  newhome
  $P/pkgit-plain -qfi "$url" > "$H/out" 2>&1
  printf "pkgit -qfi %-36s files left under ~/.local: %s\n" "$url" "$(left)"
done
echo "(each run started with: share/other-app/file share/pkgit/alpha/HEAD/file share/pkgit/beta/HEAD/file)"

echo "===== same URLs without the force flag ====="
for url in 'https://example.invalid/user/repo/' 'https://example.invalid/user/..'; do
  newhome
  $P/pkgit-plain -qi "$url" > "$H/out" 2>&1
  printf "pkgit -qi %-37s files left under ~/.local: %s\n" "$url" "$(left)"
done
