# INSTALL japanophile-mcp

## Windows app (recommended)

1. Download `japanophile-mcp-0.4.0-setup.exe` from the
   [latest release](https://github.com/sandraschi/japanophile-mcp/releases/latest).
2. Run it. The installer is not code-signed, so Windows SmartScreen may warn: choose
   **More info > Run anyway**.
3. Open **Japanophile MCP** from the Start menu. The first start takes a little longer.

This installs the whole workstation with the full vocabulary database. It needs the Microsoft Edge
WebView2 runtime, which Windows 11 already has.

Your quiz progress and settings are kept in `%LOCALAPPDATA%\com.sandraschi.japanophile-mcp\data`.
Updating keeps them. Progress of an installed 0.3.1 is copied there at the first start.

Optional: Chat needs a local or cloud LLM (Settings). Reading aloud, Library and media search need the
companion servers listed in [docs/CONFIGURATION.md](docs/CONFIGURATION.md).

## Claude Desktop only

The `.mcpb` bundle adds the MCP tools to Claude Desktop. It does not install the app, and it does
not contain the large vocabulary database: `vocab` searches then return a missing-data message, while
kanji, JLPT quiz and knowledge pages work.

In PowerShell:

```powershell
irm https://github.com/sandraschi/japanophile-mcp/releases/latest/download/install.ps1 | iex
```

Or download `japanophile-mcp-0.4.0.mcpb` from the release and open it with Claude Desktop.
The v0.3.1 bundle does not start; replace it.

## Learning corpora in a source checkout

Committed under `data/` (see `data/README.md`):

- `kanji.db` (~135MB) - vocab, jmdict, Tatoeba examples, jlpt_vocabulary
- `wakan_vocab.json` (~33MB) - extended vocab JSON (future tools)

`kanji.db` is stored in Git LFS. If vocab reports it missing after a clone, install
Git LFS and run `git lfs pull`.
Maintainers only: `pwsh -File scripts/vendor_from_donor.ps1` to refresh from the
historical donor checkout, then commit.

Without `kanji.db`, `vocab` and example APIs return a clear missing-data message.
Kanji lookup, JLPT quiz, and knowledge pages work from `assets/seed/`.

## Running from source

See [docs/DEVELOPMENT.md](docs/DEVELOPMENT.md), also for ports and building.
