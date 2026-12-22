#!/bin/bash
# PK-F: the fixed build log path in /tmp, with two different accounts.
# Run as: unshare --map-auto --map-root-user -m -n bash tmplog.sh
# A private tmpfs is mounted on /tmp, so the real /tmp is not touched.
SRC=/path/to/pkgit
W=$(mktemp -d /dev/shm/csc-pk.XXXXXX); chmod 755 "$W"
cp /tmp/pkgit-audit/pkgit-plain "$W/pkgit"
mount -t tmpfs -o mode=1777 tmpfs /tmp

mkhome() { # $1 = uid
  H="$W/home$1"; mkdir -p "$H/.config/pkgit" "$H/.local/share/pkgit/demo"
  cp "$SRC/config/init.lua" "$H/.config/pkgit/init.lua"
  printf 'all:\n\t@echo building demo\n' > "$H/.local/share/pkgit/demo/Makefile"
  chown -R "$1:$1" "$H"
}
build_as() { # $1 = uid
  setpriv --reuid "$1" --regid "$1" --clear-groups env HOME="$W/home$1" sh -c "cd \$HOME/.local/share/pkgit/demo && $W/pkgit -b demo" 2>&1 \
    | sed 's/\x1b\[[0-9;]*m//g' | grep -vE "is not a (table|function)" | grep -E "built|no usable|ermission|denied|failed|borked" | head -4 | sed 's/^/    /'
}
mkhome 1; mkhome 2

echo "account 2 builds a package while /tmp/pkgit_build.log does not exist:"
build_as 2
echo "  log file afterwards: $(stat -c 'owner uid=%u mode=%a' /tmp/pkgit_build.log 2>/dev/null)"
echo "account 1 now builds its own package (the log file belongs to account 2):"
build_as 1
echo "  account 1 can read account 2's build log: $(setpriv --reuid 1 --regid 1 --clear-groups cat /tmp/pkgit_build.log 2>&1 | head -1)"
