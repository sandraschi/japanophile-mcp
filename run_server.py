"""Entry point of the frozen backend: HTTP for the app, `--stdio` for MCP clients."""

import _datetime  # noqa: F401  (frozen builds miss these two unless imported here)
import _strptime  # noqa: F401
import os
import sys

if __name__ == "__main__":
    if "--stdio" in sys.argv[1:] or os.getenv("MCP_TRANSPORT") == "stdio":
        from japanophile_mcp.server import main
    else:
        from japanophile_mcp.http import main
    sys.exit(main())
