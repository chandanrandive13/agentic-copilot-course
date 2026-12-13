"""Reference answer for Lab 03: tests/api/test_legacy_task_checks.py, corrected.

Fixes A1–A8 from the review (see solutions/lab03/README.md).
The file name does not start with test_, so pytest does not collect it from here.
"""
import requests


def test_create_task_returns_201_with_its_title_and_an_id(api_base_url, auth_headers, test_task_data):
    resp = requests.post(f"{api_base_url}/tasks", json=test_task_data,       # A1: fixture URL
                         headers=auth_headers, timeout=10)                    # A8: shared headers
    try:
        assert resp.status_code == 201, f"Expected 201, got {resp.status_code}: {resp.text}"
        body = resp.json()
        assert body["title"] == test_task_data["title"], "Title should round-trip"   # A5
        assert isinstance(body["id"], int), "A new task should have an integer id"
    finally:                                                                  # A4: clean up what we created
        if resp.status_code == 201:
            requests.delete(f"{api_base_url}/tasks/{resp.json()['id']}", headers=auth_headers, timeout=10)
    # A2: no time.sleep — the response is already complete


def test_list_tasks_includes_a_task_that_was_just_created(api_base_url, auth_headers, created_task):
    resp = requests.get(f"{api_base_url}/tasks", headers=auth_headers, timeout=10)
    assert resp.status_code == 200, f"Expected 200, got {resp.status_code}"
    ids = [t["id"] for t in resp.json()]                                      # A6: assert, don't print
    assert created_task["id"] in ids, "The created task should be listed"


def test_delete_unknown_task_returns_404(api_base_url, auth_headers):        # A3: names say what is checked
    resp = requests.delete(f"{api_base_url}/tasks/999999", headers=auth_headers, timeout=10)
    assert resp.status_code == 404, f"Expected 404, got {resp.status_code}"  # A7: no try/except, one exact status
