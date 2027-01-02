"""Step definitions: readiness metrics primary user flow (API-backed)."""
import tempfile
from pathlib import Path

import pytest
from fastapi.testclient import TestClient
from pytest_bdd import given, scenario, then, when

import main

FEATURE = Path(__file__).resolve().parents[2] / "openspec" / "squadron-scheduler.feature"


@scenario(str(FEATURE), "Readiness metrics answer the primary question")
def test_readiness_primary_question():
    """Four-ship morning go exposes executable % and derived next-action."""


@pytest.fixture
def api_client():
    tmp = tempfile.NamedTemporaryFile(suffix=".db", delete=False)
    tmp.close()
    main.configure(tmp.name)
    client = TestClient(main.app)
    yield client
    Path(tmp.name).unlink(missing_ok=True)


@pytest.fixture
def context():
    return {}


@given("a squadron with seeded aircraft, aircrew, and sorties")
def seeded_squadron(api_client):
    aircraft = api_client.get("/aircraft").json()
    assert len(aircraft) >= 4
    assert len(api_client.get("/sorties").json()) >= 4


@given("the board uses an IxDF decision-first layout")
def decision_first_board(api_client):
    snap = api_client.get("/metrics").json()
    assert "executable_pct" in snap
    assert "next_action" in snap


@given("the four-ship morning go is on the board")
def four_ship_morning_go(api_client):
    r = api_client.post("/demo/stages/05-crew-ready")
    assert r.status_code == 200


@when("I view the dashboard")
def view_dashboard(api_client, context):
    r = api_client.get("/metrics")
    assert r.status_code == 200
    context["metrics"] = r.json()


@then("I see executable percent as the primary metric")
def primary_executable_metric(context):
    snap = context["metrics"]
    assert snap["executable_pct"] == 100
    assert snap["executable"] == snap["sorties_total"]


@then("I see supporting counts for tails, loadouts, crew, and airborne")
def supporting_counts(context):
    snap = context["metrics"]
    assert snap["tails_assigned"] == 4
    assert snap["loadouts_applied"] == 4
    assert snap["crew_complete"] == 4
    assert snap["airborne"] == 0
    assert snap["aircraft_available"] == 4


@then("I see a next-action derived from the most common blocker")
def next_action_from_blockers(context):
    assert context["metrics"]["next_action"] == "all lines executable"