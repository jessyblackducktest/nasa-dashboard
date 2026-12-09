"""Behaviour tests for the dashboard API.

These pin what each endpoint returns, not how it is implemented, so they pass
both before and after a dependency upgrade or a scripted remediation (Stage 5,
Signal agentic fix). They deliberately do not assert on the intentional flaws.
"""
from datetime import date
from unittest.mock import patch

import requests

from tests.conftest import fake_response


def test_index_serves_dashboard(client):
    resp = client.get("/")
    assert resp.status_code == 200
    assert b"<html" in resp.data.lower()


# --- APOD -----------------------------------------------------------------

def test_apod_returns_nasa_payload_for_requested_date(client):
    payload = {"title": "Pillars of Creation", "date": "2026-12-01", "media_type": "image"}
    with patch("app.requests.get", return_value=fake_response(payload)) as get:
        resp = client.get("/api/apod?date=2026-12-01")
    assert resp.status_code == 200
    assert resp.get_json() == payload
    params = get.call_args.kwargs["params"]
    assert params["date"] == "2026-12-01"
    assert "api_key" in params


def test_apod_defaults_to_today(client):
    with patch("app.requests.get", return_value=fake_response({})) as get:
        client.get("/api/apod")
    assert get.call_args.kwargs["params"]["date"] == date.today().isoformat()


def test_apod_upstream_failure_returns_502(client):
    with patch("app.requests.get", side_effect=requests.ConnectionError("down")):
        resp = client.get("/api/apod")
    assert resp.status_code == 502
    assert "error" in resp.get_json()


# --- Mars -----------------------------------------------------------------

def test_mars_caps_photos_at_twelve_and_reports_total(client):
    photos = [{"id": i} for i in range(30)]
    with patch("app.requests.get", return_value=fake_response({"photos": photos})) as get:
        resp = client.get("/api/mars?sol=42")
    body = resp.get_json()
    assert resp.status_code == 200
    assert len(body["photos"]) == 12
    assert body["total"] == 30
    assert body["sol"] == "42"
    assert get.call_args.kwargs["params"]["sol"] == "42"


def test_mars_defaults_to_sol_1000(client):
    with patch("app.requests.get", return_value=fake_response({"photos": []})):
        body = client.get("/api/mars").get_json()
    assert body["sol"] == "1000"
    assert body["photos"] == []


def test_mars_upstream_http_error_returns_502(client):
    with patch("app.requests.get", return_value=fake_response({}, ok=False, status=500)):
        resp = client.get("/api/mars")
    assert resp.status_code == 502


# --- Near Earth Objects -----------------------------------------------------

def _neo(name, km):
    return {"name": name, "close_approach_data": [{"miss_distance": {"kilometers": str(km)}}]}


def test_neo_sorts_by_miss_distance_and_caps_at_ten(client):
    today = date.today().isoformat()
    objects = [_neo(f"rock-{i}", 1000 * (15 - i)) for i in range(15)]
    payload = {"near_earth_objects": {today: objects}}
    with patch("app.requests.get", return_value=fake_response(payload)):
        body = client.get("/api/neo").get_json()
    assert body["date"] == today
    assert body["count"] == 15
    assert len(body["objects"]) == 10
    distances = [float(o["close_approach_data"][0]["miss_distance"]["kilometers"]) for o in body["objects"]]
    assert distances == sorted(distances)
    assert body["objects"][0]["name"] == "rock-14"


def test_neo_with_no_objects_today(client):
    with patch("app.requests.get", return_value=fake_response({"near_earth_objects": {}})):
        body = client.get("/api/neo").get_json()
    assert body["count"] == 0
    assert body["objects"] == []


# --- ISS ------------------------------------------------------------------

def test_iss_merges_position_and_crew(client):
    position = {"message": "success", "iss_position": {"latitude": "1.0", "longitude": "2.0"}}
    crew = {"people": [{"name": "A. Astronaut", "craft": "ISS"}]}
    with patch("app.requests.get", side_effect=[fake_response(position), fake_response(crew)]):
        body = client.get("/api/iss").get_json()
    assert body["iss_position"] == position["iss_position"]
    assert body["crew"] == crew["people"]


def test_iss_tolerates_crew_lookup_failure(client):
    position = {"message": "success", "iss_position": {"latitude": "0", "longitude": "0"}}
    with patch("app.requests.get", side_effect=[fake_response(position), fake_response({}, ok=False, status=503)]):
        body = client.get("/api/iss").get_json()
    assert body["crew"] == []


# --- Layout import ----------------------------------------------------------

def test_layout_import_round_trips_a_plain_layout(client):
    layout = "panels:\n  - apod\n  - mars\ncolumns: 2\n"
    resp = client.post("/api/layout", data=layout, content_type="application/x-yaml")
    assert resp.status_code == 200
    assert resp.get_json() == {"panels": ["apod", "mars"], "columns": 2}
