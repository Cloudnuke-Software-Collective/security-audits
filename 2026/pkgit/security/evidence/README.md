# Test records for the pkgit security findings

All tests ran against pkgit master `c251d37` with networking disabled, in throwaway home
directories. Paths in the scripts are placeholders: `/path/to/pkgit` is a checkout of
that revision, and `/tmp/pkgit-audit` holds two builds of it, `pkgit-asan`
(AddressSanitizer) and `pkgit-plain` (the normal project flags).

| File | Covers |
|---|---|
| `run.sh`, `run.txt` | PK-S1, PK-S2, PK-S5, and the argument parsing check |
| `run-c.sh`, `run-c.txt` | PK-S3 |
| `tmplog.sh`, `tmplog.txt` | PK-S4 |

Section labels in the logs predate the final numbering: PK-A is PK-S1, PK-B is PK-S2,
PK-C is PK-S3, PK-D is PK-S5, and the `/tmp` log test is PK-S4.

In `run.txt` the PK-C section shows no deletion. That run passed the flags as
`-q -i -f`, where the install happens before `-f` is read. `run-c.txt` repeats it with
`-qfi` and is the record for PK-S3.

`run-c.sh` deletes files under the home directory it is given. Run it only with a
throwaway `HOME`, as the script does.
