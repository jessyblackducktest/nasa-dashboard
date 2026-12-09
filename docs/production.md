# Production release: nasa-dashboard 1.2.3 (demo)

> Demo fixture for the risk comparison beat. Figures match `test-data/risk-comparison.md` and are illustrative, not live scan results.

| Field | Value |
|---|---|
| Version | 1.2.3 |
| Status | In production |
| Policy status | Passing (no Critical) |
| Risk score | 18 |
| Open vulnerabilities | Critical 0 · High 1 · Medium 3 |
| Exceptions in force | 1 (see `test-data/exception-example.md`) |

## What's in it
- Dashboard panels: APOD, Mars rover photos, Near Earth Objects, ISS position.
- Dependencies pinned in `requirements.txt` and `package/package.json`.

## Security notes
- The one open High is tracked under a time-boxed exception with compensating controls.
- Next review: at the 2.0.0 release decision.
