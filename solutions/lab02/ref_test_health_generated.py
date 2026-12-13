"""Lab 02 step 3 reference: "Generate a test that checks the /health endpoint returns 200."

What a reply looks like once the instruction files are applied. Each comment names the rule it follows.
Not collected by pytest from this folder.
"""
import requests


def test_get_health_when_api_running_returns_200(api_base_url: str) -> None:   # name: action_condition_expected; type hints
    resp = requests.get(f"{api_base_url}/health", timeout=10)                  # URL from the fixture, never hardcoded; f-string
    assert resp.status_code == 200, f"Expected 200, got {resp.status_code}: {resp.text}"   # one logical assertion, with a message
