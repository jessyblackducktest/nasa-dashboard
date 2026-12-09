# Demo automation entry points. Skeleton from Session 0; targets marked TODO
# are filled in by the session named next to them (see docs/PLAN.md section 5).
# Nothing here prints secret values: health checks report only set/unset.

PYTHON ?= python3
PORT   ?= 5000

# Secret names the demo expects (see docs/NAMING.md). Values come from env or Keeper.
REQUIRED_ENV := POLARIS_SERVER_URL POLARIS_ACCESS_TOKEN
OPTIONAL_ENV := BLACKDUCKSCA_URL BLACKDUCKSCA_TOKEN NASA_API_KEY

.DEFAULT_GOAL := help
.PHONY: help health test check-names run lint-workflows reset cluster-up deploy cluster-down scan-polaris scan-sca scan-container scan-iac scan-coverity scan-signal

help: ## List targets
	@grep -E '^[a-zA-Z_-]+:.*## ' $(MAKEFILE_LIST) | awk -F':.*## ' '{printf "  %-16s %s\n", $$1, $$2}'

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

test: ## Run unit tests (mocked, no network). Override the interpreter with PYTHON=path/to/python
	@$(PYTHON) -c "import flask, pytest" 2>/dev/null || { echo "$(PYTHON) lacks flask/pytest: pip install -r requirements.txt pytest, or run make test PYTHON=<venv python>"; exit 1; }
	$(PYTHON) -m pytest -q tests

check-names: ## Check demo-env-* token names follow docs/NAMING.md
	@bash .github/scripts/check-token-names.sh

run: ## Run the app locally on PORT (default 5000)
	FLASK_APP=app.py $(PYTHON) -m flask run --port $(PORT)

lint-workflows: ## Lint GitHub workflows with actionlint, if installed
	@if command -v actionlint >/dev/null 2>&1; then actionlint; else echo "actionlint not installed (brew install actionlint)"; exit 1; fi

reset: ## Reset demo state (TODO Session 3/7)
	@echo "reset: not implemented yet (Session 3 per-stage resets, Session 7 make reset)"

cluster-up: ## Create the local k3d demo cluster (TODO Session 6; needs a container runtime)
	@echo "cluster-up: not implemented yet (Session 6). Primary target is local k3d; managed cloud is a disabled backup (docs/ENVIRONMENTS.md)."

deploy: ## Build the image and helm install k8s/ into the current kube context (TODO Session 6)
	@echo "deploy: not implemented yet (Session 6)"

cluster-down: ## Delete the local k3d demo cluster (TODO Session 6)
	@echo "cluster-down: not implemented yet (Session 6)"

scan-polaris: ## Polaris SAST+SCA runs from GitHub Actions on push (TODO: workflow_dispatch)
	@echo "Polaris scans run from .github/workflows/polaris.yml on push. UI-triggered scans fail for this project (PLAN 2c)."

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
