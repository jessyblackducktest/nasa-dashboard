"""Keep api/openapi.yml in step with the Flask routes, so API scans cover every endpoint."""
import os

import yaml

import app as app_module

SPEC = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "api", "openapi.yml")


def _spec():
    with open(SPEC) as f:
        return yaml.safe_load(f)


def test_spec_documents_every_route():
    routes = {r.rule for r in app_module.app.url_map.iter_rules() if r.endpoint != "static"}
    assert set(_spec()["paths"]) == routes


def test_spec_methods_match_routes():
    spec_paths = _spec()["paths"]
    for rule in app_module.app.url_map.iter_rules():
        if rule.endpoint == "static":
            continue
        methods = {m.lower() for m in rule.methods} - {"head", "options"}
        assert set(spec_paths[rule.rule]) == methods, rule.rule
