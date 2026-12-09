# NASA Dashboard threat model (demo)

> Demo fixture. The flaws below are **intentional** so scanners have something to find. Do not fix them outside a scripted remediation scenario (see `CLAUDE.md`).

## System overview
A Flask app (`app.py`) serves a single-page dashboard (`templates/index.html`) and a JSON API (`api/openapi.yml`). It calls NASA APIs (`api.nasa.gov`) with an API key from `NASA_API_KEY`, and Open Notify (`api.open-notify.org`) over plain HTTP. It ships as a container (`Dockerfile`) and a Helm chart (`k8s/`). There is no authentication and no database.

## Trust boundaries
1. Browser to Flask app: untrusted query strings and request bodies.
2. Flask app to NASA / Open Notify: third-party data; Open Notify is plain HTTP.
3. Container to host: set by the Helm chart.
4. CI to Polaris / Black Duck: tokens held as GitHub secrets.

## Threats (STRIDE) and where the demo shows them
| # | Threat | STRIDE | Where | CWE | Shown by |
|---|---|---|---|---|---|
| T1 | OS command injection through the `date` parameter of `/api/apod-download` (shell `curl`) | Elevation of privilege | `app.py` | CWE-78 | Polaris SAST, Coverity, fAST Dynamic |
| T2 | Unsafe YAML deserialization in `/api/layout` (`yaml.load` with `FullLoader`, PyYAML 5.3.1) | Elevation of privilege | `app.py` | CWE-502 | Polaris SAST and SCA |
| T3 | Flask debug server enabled (`app.run(debug=True)`) | Elevation of privilege | `app.py` | CWE-489 | SAST |
| T4 | Unvalidated query parameters forwarded to upstream APIs | Tampering | `/api/apod`, `/api/mars` | CWE-20 | SAST, DAST |
| T5 | Plain-HTTP upstream (Open Notify) | Tampering, info disclosure | `/api/iss` | CWE-319 | SAST |
| T6 | Sample flaws: SQL injection, command injection, pickle, path traversal, MD5, XXE | Various | `src/vulnerable/` | 89, 78, 502, 22, 327, 611 | Code Sight, Polaris, Coverity |
| T7 | Hardcoded credentials | Information disclosure | `src/secrets/hardcoded_secret.py`, `k8s/values.yaml` | CWE-798 | SAST, IaC |
| T8 | Vulnerable open source (old pins in `requirements.txt`, `package/package.json`) | Various | dependencies | n/a | Polaris SCA, Black Duck SCA |
| T9 | EOL base image `python:3.9-slim-buster` | Various | `Dockerfile` | n/a | BDBA / container scan |
| T10 | Privileged pod, `hostNetwork`, `hostPath: /`, `SYS_ADMIN`, `:latest` tag, auto-mounted service account token | Elevation of privilege | `k8s/` | n/a | IaC scan |
| T11 | Install-time telemetry script in `package/package.json` (`postinstall`) | Supply chain | `package/` | CWE-506 | SCA, malicious-package checks |
| T12 | No authentication or rate limiting on the API | Spoofing, denial of service | all routes | CWE-306 | DAST |

## Out of scope
Denial of service against NASA's APIs; anything outside the hosted demo copy. DAST and fuzzing run only against the k3d or local container target in `docs/ENVIRONMENTS.md`.
