"""Shared fixtures. Tests never call the real NASA or Open Notify APIs."""
import os
import sys
from unittest.mock import MagicMock

import pytest

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
if ROOT not in sys.path:
    sys.path.insert(0, ROOT)

import app as app_module  # noqa: E402


@pytest.fixture
def client():
    app_module.app.config["TESTING"] = True
    with app_module.app.test_client() as c:
        yield c


def fake_response(payload, ok=True, status=200):
    """A stand-in for requests.Response with just what app.py uses."""
    resp = MagicMock()
    resp.ok = ok
    resp.status_code = status
    resp.json.return_value = payload
    if ok:
        resp.raise_for_status.return_value = None
    else:
        import requests

        resp.raise_for_status.side_effect = requests.HTTPError(f"{status} error")
    return resp
