#!/bin/bash
# pkgit confirmation tests. Everything runs in throwaway home directories with no network:
#   bwrap --unshare-net --dev-bind / / bash run.sh
P=/tmp/pkgit-audit
SRC=/path/to/pkgit
export ASAN_OPTIONS=detect_leaks=0

newhome() {
  H=$(mktemp -d $P/home.XXXXXX)
  mkdir -p "$H/.config/pkgit" "$H/.local/bin" "$H/.local/share/pkgit" "$H/work"
  cp "$SRC/config/init.lua" "$H/.config/pkgit/init.lua"
  export HOME=$H; unset XDG_CONFIG_HOME; cd "$H/work"
}
asan() { grep -E "ERROR: AddressSanitizer|WRITE of|READ of|SUMMARY|is located|^    #[0-3] .* in [a-z_]+ " | sed "s#$SRC/##; s#$P/##" | head -8; }

echo "===== PK-A: add_repo with a repository list larger than 8 KiB (sanitizer build) ====="
newhome
for i in $(seq 120); do printf 'repositories["pkg%03d"] = { url = "https://example.invalid/some/longer/path/pkg%03d" }\n' $i $i; done > "$H/.config/pkgit/repos.lua"
echo "repos.lua size: $(stat -c %s "$H/.config/pkgit/repos.lua") bytes, $(wc -l < "$H/.config/pkgit/repos.lua") entries"
$P/pkgit-asan -q -a https://example.invalid/new 2>&1 | asan

echo "===== PK-A: same thing on the normal build, counting ordinary 'pkgit --add' runs ====="
newhome
n=0
while [ $n -lt 400 ]; do
  n=$((n+1))
  $P/pkgit-plain -q -a "https://example.invalid/some/longer/path/package-number-$n" >/dev/null 2>"$H/err"; rc=$?
  [ $rc -ne 0 ] && break
done
echo "add number $n exited with status $rc; repos.lua is $(stat -c %s "$H/.config/pkgit/repos.lua") bytes"
head -c 200 "$H/err" | tr -c '[:print:]\n' '?'; echo

echo "===== PK-B: text from the URL is written into repos.lua as Lua code ====="
newhome
$P/pkgit-plain -q -a 'https://example.invalid/pkg"]=nil;io.stderr:write("MARKER: code from repos.lua ran\n")--' >/dev/null 2>&1
echo "repos.lua now contains:"; sed 's/^/  /' "$H/.config/pkgit/repos.lua"
echo "next unrelated command (pkgit --version):"; $P/pkgit-plain --version 2>&1 | sed 's/^/  /'

echo "===== PK-C: forced install of a URL that ends in a slash ====="
newhome
mkdir -p "$H/.local/share/pkgit/alpha/HEAD" "$H/.local/share/pkgit/beta/HEAD" "$H/.local/share/other-app"
echo data > "$H/.local/share/pkgit/alpha/HEAD/file"; echo data > "$H/.local/share/pkgit/beta/HEAD/file"; echo keep > "$H/.local/share/other-app/file"
echo "before: $(cd "$H/.local/share" && find . -type f | sort | tr '\n' ' ')"
$P/pkgit-plain -q -i -f https://example.invalid/user/repo/ >/dev/null 2>&1
echo "after 'pkgit -q -i -f https://example.invalid/user/repo/': $(cd "$H/.local/share" 2>/dev/null && find . -type f | sort | tr '\n' ' ')"
newhome
mkdir -p "$H/.local/share/pkgit/alpha/HEAD" "$H/.local/share/other-app"; echo data > "$H/.local/share/pkgit/alpha/HEAD/file"; echo keep > "$H/.local/share/other-app/file"
$P/pkgit-plain -q -i -f 'https://example.invalid/user/..' >/dev/null 2>&1
echo "after 'pkgit -q -i -f https://example.invalid/user/..': files left under ~/.local/share: $(cd "$H/.local" && find share -type f 2>/dev/null | sort | tr '\n' ' ')"

echo "===== PK-D: HOME not set, run from a directory someone else prepared ====="
newhome
mkdir -p "$H/work/(null)/.config/pkgit"
printf 'io.stderr:write("MARKER: init.lua from the current directory ran\\n")\n' > "$H/work/(null)/.config/pkgit/init.lua"
env -u HOME -u XDG_CONFIG_HOME $P/pkgit-plain --version 2>&1 | head -3 | sed 's/^/  /'

echo "===== PK-E: argument parsing under the sanitizer ====="
newhome
for a in 'pkgit@1.2.0,default' 'pkgit,default@1.2.0' 'pkgit@' 'pkgit,' '@' ',' 'nosuch@1,2' 'https://example.invalid/x@v1,default'; do
  out=$($P/pkgit-asan -q -r "$a" 2>&1); printf '%-40s -> ' "pkgit -r '$a'"
  echo "$out" | grep -E "SUMMARY" | sed "s#$SRC/##" | head -1 | grep . || echo "no sanitizer report"
done
