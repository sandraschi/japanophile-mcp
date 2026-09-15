"""Live regression test for the /mcp streamable-HTTP mount.

Guards against the double-prefix and dropped-lifespan bugs: a bare
`app.mount("/mcp", server.mcp.http_app())` looks fine at startup (no
warning, mount succeeds) but the real MCP client fails during
`initialize()` because (a) FastAPI never runs the sub-app's own lifespan,
so the streamable-HTTP session manager never starts, and (b) http_app()'s
own route defaults to "/mcp", making the live path "/mcp/mcp" once
mounted. TestClient's in-process lifespan handling and fastmcp.Client's
in-memory FastMCP transport both dodge this class of bug, so this test
runs a real uvicorn server and connects with a real HTTP MCP client.
"""

import socket
import threading
import time

import pytest
import uvicorn
from fastmcp import Client

from japanophile_mcp.http import build_app


def _free_port() -> int:
    with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as s:
        s.bind(("127.0.0.1", 0))
        return s.getsockname()[1]


@pytest.fixture
def live_server():
    port = _free_port()
    config = uvicorn.Config(build_app(), host="127.0.0.1", port=port, log_level="warning")
    server = uvicorn.Server(config)
    thread = threading.Thread(target=server.run, daemon=True)
    thread.start()
    deadline = time.monotonic() + 30
    while not server.started:
        if not thread.is_alive() or time.monotonic() > deadline:
            pytest.fail("uvicorn did not start")
        time.sleep(0.05)
    try:
        yield f"http://127.0.0.1:{port}/mcp"
    finally:
        server.should_exit = True
        thread.join(timeout=5)


async def test_mcp_client_lists_tools_over_real_http(live_server):
    async with Client(live_server) as client:
        tools = await client.list_tools()
    names = {t.name for t in tools}
    assert "kanji" in names
    assert "jlpt" in names
