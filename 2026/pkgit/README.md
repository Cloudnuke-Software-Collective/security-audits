# pkgit audit reports

Cloudnuke Software Collective · Published 19 December 2026

[Project](https://git.symlinx.net/pkgit/) · [Reviewed master revision](https://git.symlinx.net/pkgit/commit/?id=c251d37c98efba534766e914f7392cc7a0470351)

## [Defensive security audit](defensive/)

The review covers source approval, dependency records, build isolation and recovery. A clean user-local installation passed. Four package lifecycle checks fell short of the expected behavior in isolated tests. We recommend holding off on unattended updates until recovery is demonstrated.

[PDF](defensive/pkgit-defensive-audit.pdf) · [Evidence guide](defensive/evidence/)

## [Reliability audit](reliability/)

The 18 December review documents ten findings about command parsing, status reporting, configuration and builds. It distinguishes the default branch from the 1.2.0 tag and the indev branch.

[PDF](reliability/pkgit-audit.pdf) · [Evidence guide](reliability/evidence/) · [Download the reliability logs](reliability/pkgit-evidence.zip)

The reports describe the tested revisions. Neither assigns vulnerability severity scores.
