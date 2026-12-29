"""The installer test reads this log to prove that the app's pages reach the backend."""

from fastapi.testclient import TestClient

from japanophile_mcp.http import build_app


def test_request_log_counts_other_requests_only() -> None:
    client = TestClient(build_app())
    before = client.get("/api/v1/request-log").json()["count"]
    client.get("/health", headers={"Origin": "http://tauri.localhost"})
    client.get("/api/v1/request-log")
    log = client.get("/api/v1/request-log").json()
    assert log["count"] == before + 1
    entry = log["requests"][-1]
    assert (entry["path"], entry["status"], entry["origin"]) == (
        "/health",
        200,
        "http://tauri.localhost",
    )
