# Demo automation entry points. Skeleton from Session 0; targets marked TODO
# are filled in by the session named next to them (see docs/PLAN.md section 5).
# Nothing here prints secret values: health checks report only set/unset.

# Use the project venv from `make setup` when it exists.
PYTHON ?= $(if $(wildcard .venv/bin/python),.venv/bin/python,python3)
PORT   ?= 5000
comma  := ,

# Secret names the demo expects (see docs/NAMING.md). Values come from env or Keeper.
REQUIRED_ENV := POLARIS_SERVER_URL POLARIS_ACCESS_TOKEN
OPTIONAL_ENV := BLACKDUCKSCA_URL BLACKDUCKSCA_TOKEN NASA_API_KEY

.DEFAULT_GOAL := help
.PHONY: help health setup test check-names run lint-workflows reset reset-1 reset-2 reset-6 demo-1 demo-2 demo-4 demo-6 seed-6 demo-8 demo-9 demo-17 demo-17-fix reset-17 demo-18 polaris-seed scan-polaris-showcase cluster-up deploy cluster-down scan-polaris scan-sca scan-container scan-iac scan-coverity scan-signal

help: ## List targets
	@grep -E '^[a-zA-Z0-9_-]+:.*## ' $(MAKEFILE_LIST) | awk -F':.*## ' '{printf "  %-16s %s\n", $$1, $$2}'

health: ## Local checks: tools, app compiles, required env names set (values never printed)
	@echo "== tools"
	@for t in git $(PYTHON) docker k3d kubectl helm actionlint; do \
	  if command -v $$t >/dev/null 2>&1; then echo "  ok      $$t"; else echo "  missing $$t"; fi; done
	@echo "== app"
	@$(PYTHON) -m py_compile app.py && echo "  ok      app.py compiles"
	@test -f requirements.txt && echo "  ok      requirements.txt present"
	@if [ -d tests ]; then echo "  ok      tests/ present"; else echo "  missing tests/ (Session 1)"; fi
	@if [ -f .env.example ]; then echo "  ok      .env.example present"; else echo "  missing .env.example (Session 1)"; fi
	@echo "== env (names only)"
	@for v in $(REQUIRED_ENV); do \
	  if [ -n "$$(printenv $$v)" ]; then echo "  set     $$v"; else echo "  unset   $$v (required for scans)"; fi; done
	@for v in $(OPTIONAL_ENV); do \
	  if [ -n "$$(printenv $$v)" ]; then echo "  set     $$v"; else echo "  unset   $$v (optional)"; fi; done
	@echo "health: local checks done (remote instance checks: TODO Session 7)"

setup: ## Create .venv (Python 3.9, as CI) with the app's pinned deps and pytest; needs uv
	@command -v uv >/dev/null || { echo "setup needs uv (brew install uv)"; exit 1; }
	uv venv -q --python 3.9 .venv
	@# cryptography, lxml and gunicorn are skipped: the app and tests don't import them,
	@# and their old pins need OpenSSL/libxml2 headers to build on macOS.
	grep -vE '^(cryptography|lxml|gunicorn)==' requirements.txt | uv pip install -q --python .venv/bin/python -r - pytest
	@echo "setup: .venv ready; run make test"

test: ## Run unit tests (mocked, no network). Override the interpreter with PYTHON=path/to/python
	@$(PYTHON) -c "import flask, pytest" 2>/dev/null || { echo "$(PYTHON) lacks flask/pytest: pip install -r requirements.txt pytest, or run make test PYTHON=<venv python>"; exit 1; }
	$(PYTHON) -m pytest -q tests

check-names: ## Check demo-env-* token names follow docs/NAMING.md
	@bash .github/scripts/check-token-names.sh

run: ## Run the app locally on PORT (default 5000)
	FLASK_APP=app.py $(PYTHON) -m flask run --port $(PORT)

lint-workflows: ## Lint GitHub workflows with actionlint, if installed
	@if command -v actionlint >/dev/null 2>&1; then actionlint; else echo "actionlint not installed (brew install actionlint)"; exit 1; fi

# Scenario stages (docs/SCENARIOS.md). Writes are listed and confirmed first;
# pass ARGS=--dry-run to only list, ARGS=--yes to skip the prompt.
demo-1: ## Stage 1: demo branch + commit, run Polaris and SCA on it
	@bash scenarios/stage-01-commit-and-scan.sh $(ARGS)

demo-2: ## Stage 2: open a demo PR with one new intentional flaw (Polaris PR comment)
	@bash scenarios/stage-02-pr-feedback.sh $(ARGS)

demo-4: ## Stage 4: exception and Jira talk track (read-only)
	@bash scenarios/stage-04-exception-jira.sh

demo-6: ## Stage 6: check sca377 is ready for the SBOM blast-radius demo (read-only)
	@bash scenarios/stage-06-sbom-blast-radius.sh

seed-6: ## Stage 6: set the runbook's remediation-status spread on sca377
	@bash scenarios/stage-06-seed.sh $(ARGS)

demo-8: ## Stage 8: container scan of the EOL base image (REF=main)
	@bash scenarios/stage-08-container.sh $(or $(REF),main) $(ARGS)

demo-9: ## Stage 9: IaC scan of the Helm chart (REF=main)
	@bash scenarios/stage-09-iac.sh $(or $(REF),main) $(ARGS)

demo-17: ## Stage 17: open a PR that the Polaris policy gate fails (vulnerable PyJWT)
	@bash scenarios/stage-17-policy-gate.sh open $(ARGS)

demo-17-fix: ## Stage 17: push the PyJWT upgrade to the open Stage 17 PR; the gate re-runs
	@bash scenarios/stage-17-policy-gate.sh fix $(ARGS)

demo-18: ## Stage 18: Polaris SCA Fix PRs on main (MAX=2, GUIDANCE=SHORT_TERM,LONG_TERM)
	gh workflow run polaris-showcase.yml --ref main -f scan=fix-pr -f fixpr_max_count=$(or $(MAX),2) -f fixpr_upgrade_guidance=$(or $(GUIDANCE),SHORT_TERM$(comma)LONG_TERM)

polaris-seed: ## Seed Polaris for the use-case videos: showcase scans on main + demo/release-2.0 branch
	@bash scenarios/polaris-seed.sh $(ARGS)

scan-polaris-showcase: ## Run one Polaris Showcase scan (SCAN=all|rapid-sast|companion-project|signature|build-required|binary|container) on this branch
	gh workflow run polaris-showcase.yml --ref "$(shell git branch --show-current)" -f scan=$(or $(SCAN),all)

reset-1: ## Reset Stage 1: delete demo/stage-1-* branches
	@bash scenarios/reset-github.sh stage-1 $(ARGS)

reset-2: ## Reset Stage 2: close demo PRs and delete demo/stage-2-* branches
	@bash scenarios/reset-github.sh stage-2 $(ARGS)

reset-17: ## Reset Stage 17: close the gate PR and delete demo/stage-17-* branches
	@bash scenarios/reset-github.sh stage-17 $(ARGS)

reset-6: ## Reset Stage 6: CVE-2026-40175 back to NEW on the three demo versions
	@bash scenarios/stage-06-reset.sh $(ARGS)

reset: ## Reset all scripted stages (GitHub demo/* state, then Stage 6 on sca377)
	@bash scenarios/reset-github.sh all $(ARGS)
	@if [ -n "$$BLACKDUCKSCA_TOKEN" ] || grep -qE '^BLACKDUCKSCA_TOKEN=.+' .env 2>/dev/null; then \
	  bash scenarios/stage-06-reset.sh $(ARGS); \
	else echo "reset: skipped Stage 6 (BLACKDUCKSCA_URL/BLACKDUCKSCA_TOKEN not set)"; fi

cluster-up: ## Create the local k3d demo cluster (TODO Session 6; needs a container runtime)
	@echo "cluster-up: not implemented yet (Session 6). Primary target is local k3d; managed cloud is a disabled backup (docs/ENVIRONMENTS.md)."

deploy: ## Build the image and helm install k8s/ into the current kube context (TODO Session 6)
	@echo "deploy: not implemented yet (Session 6)"

cluster-down: ## Delete the local k3d demo cluster (TODO Session 6)
	@echo "cluster-down: not implemented yet (Session 6)"

scan-polaris: ## Run the Polaris workflow on this branch (UI-triggered scans fail for this project, PLAN 2c)
	gh workflow run polaris.yml --ref "$(shell git branch --show-current)"

scan-sca: ## Run the Black Duck SCA workflow on this branch (needs gh; workflow must be on main)
	gh workflow run blackduck-sca.yml --ref "$(shell git branch --show-current)"

scan-container: ## Run the container scan workflow on this branch
	gh workflow run container-scan.yml --ref "$(shell git branch --show-current)"

scan-iac: ## Run the IaC scan workflow on this branch
	gh workflow run iac-scan.yml --ref "$(shell git branch --show-current)"

scan-coverity: ## Coverity via Bridge CLI (TODO Session 4)
	@echo "scan-coverity: not implemented yet (Session 4)"

scan-signal: ## Signal via Bridge CLI --stage signal (TODO Session 5)
	@echo "scan-signal: not implemented yet (Session 5)"
