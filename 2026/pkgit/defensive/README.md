# pkgit defensive security audit

**Cloudnuke Software Collective** / Security Audit Team / 19 December 2026

Source: https://git.symlinx.net/pkgit/   Branch: master

Reviewed commit: c251d37c98efba534766e914f7392cc7a0470351

## Decision for operators

**Keep unattended updates and shared system installations on hold for this revision.** In an isolated update test, pkgit returned success after a failed checkout replacement. Neither stored version remained in the package directory. The installed manual still contained the old text. An operator checking the exit code and package list would have missed the failed update.

For evaluation, use a disposable environment with a dedicated user, a private install directory and a restorable snapshot. Review each source revision and its build instructions before use. Check the installed files independently after each operation.

## What we assessed

We reviewed source approval, dependency tracking, privilege separation, build isolation, installation records and recovery. The four operational checks on page 3 did not meet the stated expectations in the tested workflows. Page 2 describes controls that need separate assurance. These are operational priorities, not vulnerability severity scores.

## Evidence and limits

We repeated a clean installation of pkgit as an ordinary user. We also reviewed earlier offline tests with local Git repositories and disposable homes. The earlier logs do not identify the pkgit revision individually. A fresh build from the reviewed commit matched the retained test binary byte for byte. Page 4 explains the test setup.

This assessment does not establish exploitability or certify the software. We did not test a privileged installation, external repositories, live release infrastructure or other branches. No changes were made to pkgit.

---

# Source approval and build isolation

## Source identity and publisher approval

**Operator review is documented.** The README assigns repository vetting to the user. The reviewed fetch path uses Git with an optional branch or tag and recursive checkout. The project lists signature checks as a possible future task. We could not establish automatic publisher approval from those materials.

For each approved package, record the repository, exact commit, authorized publisher and verification result. Verify signed release metadata against independently approved identities where available. Require explicit review for unsigned releases. Apply the same policy to submodules. Before building, check that the resolved commits match the approved record.

Evidence: README.md lines 13-17 and 107-110, src/fetch.c lines 67-83, TODO.md lines 18-20.

## Dependency records

**The sample recipe identifies dependencies by name and URL.** Its Git entry uses HEAD and its LuaJIT entry uses v2.1. These labels alone cannot reproduce an exact build. Record each resolved commit, the selected target and the output digest. For dependencies supplied by the host, record the version and how it was verified. Require a clear failure when a required dependency cannot be verified.

Evidence: bldit.lua lines 21-35 and README.md lines 182-204. No external dependency was authenticated in this review.

## Privilege and isolation

**A user-local install worked.** The default prefix is under the user's home directory. That limits where a cooperating recipe installs files. It does not isolate the recipe from other resources the user can access. The supplied recipes run build tools through Lua. Bubblewrap provided isolation for our test.

Use a separate build account with no personal files or credentials. Fetch approved inputs separately, disable network access during compilation and stage outputs for inspection. If system installation is necessary, grant only the final approved file-copy step elevated rights.

Evidence: config/init.lua lines 38-60 and 170-180, Makefile lines 57-62, build.txt.

---

# Installation integrity and recovery

## 01   Replacement must preserve the previous installation

**Highest priority.** The test installed a tag and HEAD, then advanced the local upstream by changing the manual. The update fetched the change but replacement failed. The package directory was empty, the old manual remained and the command returned 0. A separate clone retrieved the new text.

Stage and validate the new version separately. Switch only after success. A failed update must return an error and preserve the active files, prior checkout and other versions.

Evidence: multi-update.txt. Review src/pkg_update.c lines 78-94 and src/fetch.c lines 38-47.

## 02   Removing an older version must preserve active files

**Highest priority.** After installing v1 and then HEAD to the same prefix, removing v1 left the HEAD checkout but removed the executable and the newer manual. A retry reported that the package was already installed.

Track file ownership by version or enforce a single active version. Verify that retiring an older version leaves the active files byte-for-byte intact.

Evidence: inactive-version.txt. Review src/pkg_remove.c lines 153-188 and Makefile lines 64-67.

## 03   Installation records must reflect completed work

**High priority.** After a compiler failure, the package appeared in the installed list. The retry skipped the build and reported an existing installation even though the binary directory was missing. Record completion only after validating outputs. A normal retry must recover without manual cleanup.

Evidence: retry.txt. Review src/pkg_install.c lines 147-179 and src/search.c lines 54-70.

## 04   Freshness needs upstream evidence

**High priority.** With a matching local tag and recipe version, the Git trace showed only a local tag query during update. The upstream HEAD had advanced. The installed checkout stayed on the old commit while pkgit reported it was current.

For a tracked branch, compare the approved upstream revision with the installed commit. Report an unknown state when freshness cannot be established. Show an intentional version pin separately.

Evidence: tag-check.txt, provenance.txt and src/is_updated.c lines 31-47. See the dependency caveat on page 4.

---

# Verification and release criteria

## What passed on 19 December

We built a Git archive of the reviewed commit using GCC 16.2, GNU Make and LuaJIT in a network-disabled Bubblewrap environment. User 1000 ran make, make defconfig and make install with a temporary home and a local prefix. The executable reported 1.2.0.

The installed binary, manual and configuration matched the built binary, source manual and supplied template byte for byte. The binary mode was 0755 and the two text files were 0644. This confirms the copy step for those three files. It provides no independent proof of who published the source.

Evidence: build.txt, provenance.txt and fixture.txt. This check installs pkgit itself through Make. The four earlier checks exercise pkgit managing packages.

## How to read the earlier records

The fixtures used pkgit's Makefile, source, headers and manual. Git redirected the package URL to a local repository. The version labels in those records belong to test repositories. The two install versions shared the same user prefix.

The freshness fixture also used the project's build recipe. Setup logged two failed clones. The retained installation contained an executable. The log does not name the failed downloads. The recorded local and upstream commits and Git trace support the narrow freshness observation. Repeat it with all dependencies supplied before generalizing.

## Before enabling automation

**Maintainer:** Run the four lifecycle checks in continuous integration. Retain the installed-file manifest, commit IDs, exit status and file comparisons. Include successful operations and interrupted replacements. Require a clean retry and an intact prior installation after failure.

**Operator:** Record the approved source and dependency revisions, verify the isolated build policy and restore a known-good snapshot in a disposable environment. Confirm that the restored binary and manual match the approved record before allowing unattended changes.

**Review status:** Open. Reassess against a named revision after the controls above have been demonstrated. No remediation was tested in this review.
