# pkgit reliability audit

**Cloudnuke Software Collective**  /  Security Audit Team

18 December 2026  /  git.symlinx.net/pkgit  /  Default branch c251d37

## What a successful command means

On the default branch, we ran `pkgit --build` in an empty directory. The program printed “no usable build system was found” and returned zero. A script checking the exit status would proceed as if the build had succeeded. The same test on the 1.2.0 tag returned 1.

We found **ten reliability and documentation issues**. The first changes we recommend are to propagate failures to callers, separate arguments from commands, and reconcile the advertised package check with the operation the program actually runs.

## Which version we tested

We started with master, the branch served by the project URL. We compared selected cases with tag 1.2.0 and the newer indev branch. Their behavior differs enough that reports should include the commit ID. Findings apply to master unless another revision is named.

## Test environment

We built source snapshots in temporary, network-disabled Linux environments with GCC 16.2, GNU Make and LuaJIT 2.1. We repeated selected indev tests in a Git checkout. All three snapshots compiled. The documented local install placed the binary under the temporary user's home directory. None of the three supplied a make test target.

## Limits

The review covers build behavior, configuration, command parsing and error reporting. It does not assess exploitability, package authenticity or the trustworthiness of third-party repositories. We did not install software on the host, run a live package update or evaluate the rewrite branch.

---

# Command behavior

## 01   Failed commands can return success

On master, both an empty-directory build and `pkgit --install` without a package printed errors and returned 0. The typo `--versoin` returned 0 without a message on all three revisions. The tagged release returned 1 for the failed build, but 0 for the missing install argument.

Propagate the command result through the parser to main. Test each error alongside a successful command and check both the message and the exit status.

Source  src/main.c 24-28 and src/parse_args.c 40-88   /   Evidence  master-cli and master-controls

## 02   A search term can run a second command

On all three revisions, `pkgit --search h` printed help and `pkgit --search v` printed the version. The parser scans the argument list again and treats single letters as commands even when a previous command consumed them as search terms. Parse operands once. Verify that a one-letter search returns only matching results.

Source  src/parse_args.c 121-129 and 180-193   /   Evidence  CLI records for all three revisions

## 03   Moving a modifier changes the operation

On master and the release tag, `--quiet --search` listed pkgit, while `--search --quiet` printed nothing. The trailing flag caused the search loop to skip the default search. On all three revisions, `-q -h` printed compact help, while `-h -q` printed the full banner. Collect modifiers before execution and count only actual operands.

Source  src/parse_args.c 121-129 and 166-177   /   Evidence  master-controls and indev-options

## 04   The advertised package check performs no checks

On master, `--check` ran an animation for 16 seconds, printed “Dependencies resolved! (this does nothing)” and exited 0. On indev, the long option silently returned 0. Help still advertised `-c` as a check, although the short option dispatches to cleanup in source. We did not execute cleanup.

Remove the unsupported check from help or implement it. Give cleanup an unambiguous command and test every documented alias against its intended handler.

Source  src/check.c 25-43 and indev src/cli.c 195-196   /   Evidence  master-check and indev-options

---

# Configuration and builds

## 05   Generated configuration can be invisible to pkgit

With XDG_CONFIG_HOME set to /work/settings, make defconfig wrote to the home directory's .config folder. The next version query looked under /work/settings and failed. In a separate test we placed the supplied init.lua at /etc/pkgit/init.lua inside the sandbox. With no user config, pkgit still failed. The system lookup checks for repos.lua instead.

Use a shared path convention for setup and runtime. Verify startup with a custom XDG directory, a system configuration alone, and an ordinary user configuration.

Source  Makefile 69-74 and src/globs.c 34-50   /   Evidence  master-paths

## 06   Configuration setup reports success after a failed copy

We pointed HOME at a read-only location in the sandbox. Directory creation and copying both failed. On all three revisions, Make printed “default config installed” and exited 0. The last command in the recipe prints the success message regardless of the earlier results. Stop on failure and verify that the output file exists before announcing success.

Source  Makefile 69-74   /   Evidence  master-controls, 1.2.0-controls and indev-checkout

## 07   The documented local build forms disagree

From the parent of a valid checkout, master rejected `pkgit --build /work/src` as an invalid package. Running inside that project without a path produced an executable. Network access was disabled, so dependency fetches also logged errors. The test establishes that an executable appeared, without establishing a clean dependency resolution.

On indev, running `pkgit --build` after make clean returned 0 without producing a binary. Running make in the same directory produced one. Resolve a supplied directory and the implicit current directory through the same build path. Check the resulting artifact in both tests.

Source  README.md 143-149, src/pkg_create.c 108-129 and indev src/cli.c 72-90

Evidence  master-paths, master-selfbuild and git-indev-selfbuild

---

# Build and release consistency

## 08   Header changes and debug builds reuse old objects

After updating header timestamps, Make scheduled no compilation on any tested revision. On master and indev, running make debug immediately after a regular build left the existing binary without a libasan dependency. A clean debug build on each branch linked libasan.so.8.

Generate header dependencies and give each build mode its own objects. Verify that changing a shared header rebuilds its consumers and that switching modes works without a manual clean.

Source  Makefile 39-55   /   Evidence  controls, indev-checkout and both selfbuild logs

## 09   The 1.2.0 release identifies itself as 1.1.3

The executable built from tag 1.2.0 printed 1.1.3. The version string in that tag is hardcoded. Master printed 1.2.0. The indev branch identified its revision in a Git checkout but printed an incomplete version in an exported source tree. Check the executable against the release tag and provide a version fallback for source archives.

Source  tag 1.2.0 src/vars.c 74 and indev Makefile 19-24   /   Evidence  CLI and checkout logs

## 10   Help assigns unrelated descriptions to two options

Master describes --quiet as “add a repo” and --force as “build a package.” The manual describes reduced logging and forced installation. Both the release tag and indev use different help text. Correct the two entries on master and compare the help output with the manual before release.

Source  src/help.c 49-50 and docs/pkgit.1 104-108   /   Evidence  master-cli

## Revision record

master   c251d37c98efba534766e914f7392cc7a0470351

1.2.0   d64dc64740b7705c64c0ddbff3f989669c016955

indev   bf508bcb6a4a8f20c6e5b35dc0e0aa52f09e66eb

The companion archive contains command output and a guide to reading the test records.
