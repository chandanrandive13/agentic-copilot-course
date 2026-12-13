"""Lab 01 reference answers for the two pytest prompts (steps 1 and 3).

Not collected by pytest from this folder (the name does not start with test_).
To run: copy to tests/api/test_lab01_ref.py, start the API (npm run start:api), run pytest, delete the copy.
"""
from datetime import date, timedelta

import requests


# ---- Step 1, inline chat: POST /tasks returns 201, echoes the title, positive integer id
def test_create_task_returns_201_with_title_and_positive_id(api_base_url: str, auth_headers: dict) -> None:
    payload = {"title": "Lab 01 inline chat", "priority": "medium"}
    resp = requests.post(f"{api_base_url}/tasks", json=payload, headers=auth_headers, timeout=10)
    try:
        assert resp.status_code == 201, f"Expected 201, got {resp.status_code}: {resp.text}"
        body = resp.json()
        assert body["title"] == payload["title"], "The response should echo the submitted title"
        assert isinstance(body["id"], int) and body["id"] > 0, "id should be a positive integer"
    finally:
        if resp.status_code == 201:
            requests.delete(f"{api_base_url}/tasks/{resp.json()['id']}", headers=auth_headers, timeout=10)


# ---- Step 3, Copilot Chat: four validation tests, each asserting 400 and the error text
def _post(api_base_url: str, auth_headers: dict, payload: dict) -> requests.Response:
    return requests.post(f"{api_base_url}/tasks", json=payload, headers=auth_headers, timeout=10)


def test_create_task_missing_title_returns_400(api_base_url: str, auth_headers: dict) -> None:
    resp = _post(api_base_url, auth_headers, {"priority": "low"})
    assert resp.status_code == 400, f"Expected 400, got {resp.status_code}"
    assert "Title is required" in resp.json()["error"]


def test_create_task_title_too_long_returns_400(api_base_url: str, auth_headers: dict) -> None:
    resp = _post(api_base_url, auth_headers, {"title": "x" * 201})
    assert resp.status_code == 400, f"Expected 400, got {resp.status_code}"
    assert "must not exceed 200 characters" in resp.json()["error"]


def test_create_task_past_due_date_returns_400(api_base_url: str, auth_headers: dict) -> None:
    yesterday = (date.today() - timedelta(days=1)).isoformat()
    resp = _post(api_base_url, auth_headers, {"title": "Past due", "due_date": yesterday})
    assert resp.status_code == 400, f"Expected 400, got {resp.status_code}"
    assert "today or in the future" in resp.json()["error"]


def test_create_task_invalid_priority_returns_400(api_base_url: str, auth_headers: dict) -> None:
    resp = _post(api_base_url, auth_headers, {"title": "Bad priority", "priority": "urgent"})
    assert resp.status_code == 400, f"Expected 400, got {resp.status_code}"
    assert "Priority must be one of" in resp.json()["error"]
