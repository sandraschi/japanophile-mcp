First release with a Windows installer.

**Install:** download `japanophile-mcp-0.4.0-setup.exe` and run it. It is not code-signed, so Windows SmartScreen may warn: choose **More info > Run anyway**. It contains the web interface, the backend and the full vocabulary database.

**Claude Desktop only:** `japanophile-mcp-0.4.0.mcpb` adds the MCP tools without the app and without the large vocabulary database. **If you have the v0.3.1 bundle, replace it: it could not start in Claude Desktop.**

### New since 0.3.1

- Vocabulary search with example sentences, kana and Japanese-era conversion, study streaks and missed questions as MCP tools.
- Language pages: grammar, vocabulary, keigo, exams, phonetics, writing.
- Library page and read-aloud through optional companion servers.
- `webapp_ops` tool: page map, tour and diagnosis of the web interface.

### Fixed

- MCP over HTTP at `/mcp` works; every session failed before.
- The Logs page no longer skips entries written at the same moment.
- The app stops its backend when it closes, runs beside a source checkout, and starts on a PC without the Visual C++ runtime.
- Quiz progress and settings are kept outside the program folder.

`japanophile-mcp.mcpb` is the same bundle under a fixed name; `install.ps1` uses it. Details: [CHANGELOG](https://github.com/sandraschi/japanophile-mcp/blob/main/CHANGELOG.md).
