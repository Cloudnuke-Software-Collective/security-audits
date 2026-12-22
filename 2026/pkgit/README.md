# pkgit audit reports

Cloudnuke Software Collective · Published 19 December 2026

[Project](https://git.symlinx.net/pkgit/) · [Reviewed master revision](https://git.symlinx.net/pkgit/commit/?id=c251d37c98efba534766e914f7392cc7a0470351)

## [Security findings](security/)

Published 22 December 2026. Five findings on master `c251d37`, each reproduced offline: a stack buffer overflow when the repository list passes 8 KiB, Lua code injection through a package URL, a forced install that deletes the package store, a shared log file in `/tmp`, and configuration loaded from the current directory when `HOME` is unset.

[PDF](security/pkgit-security-findings.pdf) · [Test records](security/evidence/)

## [Defensive security audit](defensive/)

The review covers source approval, dependency records, build isolation and recovery. A clean user-local installation passed. Four package lifecycle checks fell short of the expected behavior in isolated tests. We recommend holding off on unattended updates until recovery is demonstrated.

[PDF](defensive/pkgit-defensive-audit.pdf) · [Evidence guide](defensive/evidence/)

## [Reliability audit](reliability/)

The 18 December review documents ten findings about command parsing, status reporting, configuration and builds. It distinguishes the default branch from the 1.2.0 tag and the indev branch.

[PDF](reliability/pkgit-audit.pdf) · [Evidence guide](reliability/evidence/) · [Download the reliability logs](reliability/pkgit-evidence.zip)

The reports describe the tested revisions. None assigns vulnerability severity scores.
