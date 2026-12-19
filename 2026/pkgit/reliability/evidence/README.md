# pkgit test records

Cloudnuke Software Collective / Security Audit Team / 18 December 2026

Source https://git.symlinx.net/pkgit/

- master c251d37c98efba534766e914f7392cc7a0470351
- 1.2.0 d64dc64740b7705c64c0ddbff3f989669c016955
- indev bf508bcb6a4a8f20c6e5b35dc0e0aa52f09e66eb

## Reading the logs

Each revision had a separate writable copy and home directory inside a network-disabled Bubblewrap environment. The build tools were GCC 16.2, GNU Make 4.4.1 and LuaJIT 2.1.1795877850. We used make -j4 and make defconfig as a regular user. Master and tag runs used git archive. The indev-cli and indev-controls runs also used an archive, so Git metadata queries failed. The indev-checkout, indev-options and git-indev-selfbuild records cover a Git checkout of the same commit.

Commands start with + in traced logs. Output combines standard output and errors. Color escapes were stripped and some long output was limited with head or tail. The spelling --versoin was intentional. In the self-build tests, /work/driver is a copy of the initial binary preserved outside the build tree before make clean. A zero executable_check means the file was executable. A zero asan_link_check means readelf output contained libasan. Offline dependency downloads were expected to fail. No package from a remote source was installed.

## Finding index

- 01 to 03. Compare master-cli, master-controls, 1.2.0-cli, 1.2.0-controls, indev-checkout and indev-options.
- 04. See master-check, build, indev-options and the indev short option mapping in src/cli.c lines 195-197. The cleanup action was not executed.
- 05. See master-paths. The system configuration was copied into a temporary /etc in the isolated environment.
- 06. See master-controls, 1.2.0-controls and indev-checkout. The /usr mount was read-only.
- 07. See master-paths and both selfbuild records.
- 08. See the controls, indev-checkout and both selfbuild records.
- 09 and 10. Compare build, master-cli, 1.2.0-cli, indev-cli and indev-checkout.

All record names above refer to .txt files. These logs document selected observations, not a standalone test suite.
