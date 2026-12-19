# Evidence guide

The reviewed pkgit code came from https://git.symlinx.net/pkgit/ at c251d37c98efba534766e914f7392cc7a0470351. The Git revisions printed for the sample packages refer to disposable local repositories.

- build.txt records the initial clean build check. provenance.txt records the repeat using a newly exported archive, the Bubblewrap invocation, network interfaces, file comparisons and binary hashes. The first hash is the rebuilt binary, the second the retained lifecycle test binary. The source comparison excludes compiler output. The comparison is retrospective, not a signed attestation of earlier runs.
- setup.txt records the initial Make-based fixture and successful installation. Git URL rewriting redirected the package to a local repository. Tests used separate temporary homes.
- multi-update.txt and inactive-version.txt show the update and removal cases. In these logs, a directory listing with no entries before the next command indicates an empty non-hidden listing. The manual's last line identifies which package version supplied it.
- retry.txt records an unavailable compiler selected for the first command. The retry skipped the build. No successful retry is claimed.
- tag-check.txt shows a synthetic upstream change and the old checkout ID. provenance.txt records the retained checkout's declared recipe version. Only the freshness observation is used because setup also recorded unsuccessful downloads.

These logs contain selected command output. They are not a runnable test suite or a certification.

fixture.txt records the dated archive export and source comparisons, checks the installed executable's mode and reads the test recipe from the retained Git revision. Its final grep excerpt comes from a separate preliminary run with the same recipe. The tag-check log itself records two clone failures without naming them. Attribution to dependencies is an inference from the recipe and preliminary run. The local Git comparison does not depend on the identity of those downloads.

The public copy replaces temporary host directories with /tmp/archive, /tmp/rebuild and /tmp/lifecycle, and the local account name with reviewer. Paths under /work are temporary sandbox locations.
