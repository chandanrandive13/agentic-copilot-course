"""Task creation validation: each invalid payload returns 400 with a message naming the rule (Lab 01, step 3)."""
from datetime import date, timedelta

import requests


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
