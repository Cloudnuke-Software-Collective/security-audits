# pkgit security findings

Cloudnuke Software Collective · Published 22 December 2026

[Project](https://git.symlinx.net/pkgit/) · [Reviewed master revision](https://git.symlinx.net/pkgit/commit/?id=c251d37c98efba534766e914f7392cc7a0470351) · [Test records](evidence/)

## Maintainer response

The pkgit maintainer disputes that these are security issues and regards them as
ordinary bugs. The test results below are unchanged, and each finding states how it is
reached so readers can judge for themselves. As of 22 December 2026 pkgit master is still
at the reviewed revision `c251d37`. Fixes will be noted here when they land.

## Scope and method

pkgit master `c251d37`. The indev, rewrite and 1.2.0 revisions were not tested in this
pass. All source was read by hand, then each candidate was run against local builds (one
with AddressSanitizer, one with the project's normal flags) inside throwaway home
directories with networking disabled. Scripts and raw output are in [evidence](evidence/).

## What counts as a security bug here

pkgit clones a repository and runs its Lua build recipe with the full Lua standard
library, as the user who ran pkgit. Installing a package therefore means running that
package's code. That is the design, so "a malicious package can run commands" is not
listed as a finding. The findings below are cases where something else goes wrong:
memory is corrupted, text that should be data becomes code, files outside the package
are deleted, or one local account can interfere with another.

## Summary

| ID | Finding | Triggered by | Status |
|---|---|---|---|
| PK-S1 | Stack buffer overflow when the repository list passes 8 KiB | Ordinary use: about 78 `--add` or install runs | Confirmed |
| PK-S2 | Text from a package URL is written into `repos.lua` and executed as Lua on every later run | A crafted URL in a command or a dependency entry | Confirmed |
| PK-S3 | Forced install of a URL ending in `/` or `/..` deletes the package store or all of `~/.local/share` | A pasted URL with a trailing slash plus `-f` | Confirmed |
| PK-S4 | Fixed log path `/tmp/pkgit_build.log` shared by all accounts | Any other local account | Confirmed |
| PK-S5 | With `HOME` unset the configuration is loaded from the current directory | Running pkgit from a directory someone else prepared | Confirmed |

## PK-S1 Stack buffer overflow in `add_repo`

`src/add_repo.c:33-40`.

`add_repo` reads the whole of `repos.lua` into `char rfile_contents[8192]` with `strcat`
in a loop and no length check. It runs on every `--add` and after every successful
install of a package that is not yet listed.

- Sanitizer build, 10,200 byte list: `stack-buffer-overflow`, `WRITE of size 86`, in
  `strcat` called from `add_repo` line 39.
- Normal build, starting from an empty list and running `pkgit --add` with ordinary
  URLs: the 78th run aborted with `*** stack smashing detected ***` at 8,328 bytes.

So a user with roughly 80 packages reaches this without doing anything unusual, and
from then on every add or install crashes after the overflow has already happened. The
bytes written are the contents of `repos.lua`, which include package names and URLs
taken from dependency entries, so a package can choose them. Here the stack protector
caught it. Whether it always would depends on the compiler and layout.

Fix: append the new line with `fopen(path, "a")` instead of reading and rewriting the
file.

## PK-S2 Lua code injection through the repository list

`src/add_repo.c:50-53`, loaded by `src/lua_globs.c:63-64`.

The new entry is written as `repositories["%s"] = { url = "%s" }` with the package name
and URL inserted unescaped. `repos.lua` is then executed at the start of every pkgit
command, including `--version` and `--list`.

Test: `pkgit --add` with a URL whose last path component was
`pkg"]=nil;io.stderr:write("MARKER...")--`. The file then contained that text as code,
and the next `pkgit --version` printed the marker before the version number.

Why it matters even though packages already run code: the injected code is not tied to
any package. It survives removing the package, runs on commands that are expected to be
read-only, and runs as whoever runs pkgit next, including root when the shared
`/etc/pkgit` configuration is in use. A stray double quote in a URL also makes the file
unparseable, which silently drops every saved repository.

Fix: write names and URLs with `%q`-style escaping, or reject anything outside a
conservative character set before writing.

## PK-S3 Forced install can delete the store or the whole data directory

`src/pkg_create.c:108-110`, `src/fetch.c:38-47`.

The package name is whatever follows the last `/` in the URL, with no validation. Before
cloning, a forced install removes the directory `<store>/<name>`.

Starting from two installed packages and one unrelated application directory under
`~/.local/share`:

| Command | Left afterwards |
|---|---|
| `pkgit -qfi https://example.invalid/user/repo` | everything (control) |
| `pkgit -qfi https://example.invalid/user/repo/` | only the unrelated application. The whole package store was removed |
| `pkgit -qfi https://example.invalid/user/..` | nothing. All of `~/.local/share` was removed |

A trailing slash is what a browser address bar gives you, so the first case is an easy
mistake. The same names can come from a dependency's `url` field, and `pkgit --update`
turns force on for everything it touches (`src/pkg_update.c:86`), so an update can reach
this without the user typing `-f`. Without force nothing was deleted.

Flag order also matters: `-q -i -f <url>` did not delete anything because the install
runs before `-f` is read, while `-qfi` did.

Fix: reject empty names, `.`, `..` and names containing `/`; strip trailing slashes and
`.git`; and refuse to remove any path that is not strictly inside the store.

## PK-S4 Shared, fixed log file in `/tmp`

`config/init.lua:184-242`, `bldit.lua:51-57`. The `quiet` target is the one pkgit picks
by default (`src/pkg_create.c:82-84`).

Every quiet build, install and uninstall redirects to `/tmp/pkgit_build.log`. With two
accounts on a private `/tmp`:

- Account 2 built a package. The log was created with owner 2 and mode 644.
- Account 1 then built its own package and failed with
  `/tmp/pkgit_build.log: Permission denied`.
- Account 1 could read account 2's build output.

So on a shared machine any account can stop everyone else's default builds by creating
that file, and build output is world readable. This machine has `fs.protected_symlinks`
and `fs.protected_regular` enabled, which block the classic trick of pointing the path
at another file. On a system without those settings, a build run as root would write
through such a link. That case was not tested.

`&>` is also a bash feature. Where `/bin/sh` is dash, `make &>file` runs make in the
background and returns success at once. That was not tested here because `/bin/sh` on
this machine is bash.

Fix: log under `$XDG_STATE_HOME` or the package directory, or use `mktemp`, and use
`>file 2>&1`.

## PK-S5 Configuration loaded from the current directory when `HOME` is unset

`src/globs.c:39-45`.

With neither `XDG_CONFIG_HOME` nor `HOME` set, the config path is built from a NULL
string and becomes the relative path `(null)/.config/pkgit/init.lua`. A file placed at
that path under the working directory was executed by `pkgit --version`.

This needs an environment without `HOME` (some cron and service setups) and a working
directory an attacker can write to, so it is the least likely of the five.

Fix: fall back to `getpwuid(getuid())->pw_dir`, and stop if no home can be found.

## Checked without a sanitizer report

Eight combinations of `name@version,target` arguments, including empty parts, were run
under the sanitizer build with no report. The length arithmetic in
`src/pkg_create.c:51-85` still subtracts from a name that has not been assigned yet and
is worth simplifying.

## Not covered

- The indev, rewrite and 1.2.0 revisions.
- Anything that needs a real clone. All tests ran offline, so fetch, dependency
  installation and update were read but not executed end to end.
- No fuzzing.
- Severity is not scored. Reachability is given per finding.
