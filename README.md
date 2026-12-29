# japanophile-mcp

<p align="center">
  <a href="https://github.com/sandraschi/japanophile-mcp/releases"><img src="https://img.shields.io/github/v/release/sandraschi/japanophile-mcp?style=flat-square" alt="Release"></a>
  <a href="https://github.com/casey/just"><img src="https://img.shields.io/badge/just-ready_to_go-7c5cfc?style=flat-square&logo=just&logoColor=white" alt="Just"></a>
  <a href="https://python.org"><img src="https://img.shields.io/badge/Python-3.11+-3776AB?style=flat-square&logo=python&logoColor=white" alt="Python"></a>
  <a href="https://github.com/PrefectHQ/fastmcp"><img src="https://img.shields.io/badge/FastMCP-3.4%2B-7c5cfc?style=flat-square" alt="FastMCP"></a>
  <a href="https://github.com/sandraschi/japanophile-mcp/actions/workflows/ci.yml"><img src="https://img.shields.io/github/actions/workflow/status/sandraschi/japanophile-mcp/ci.yml?branch=main&style=flat-square" alt="CI"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-yellow?style=flat-square" alt="MIT"></a>
</p>

Your Japanophile workstation: kanji/JLPT learning tools, Japanese culture knowledge box, travel and diary on the roadmap. First **-phile repo** (fleet doc: `mcp-central-docs/projects/japanophile-mcp/PHILE_PATTERN.md`). Polite name on listings; working title was weeaboo, retired to joke status.

## Install

1. Download **`japanophile-mcp-0.4.0-setup.exe`** from the [latest release](https://github.com/sandraschi/japanophile-mcp/releases/latest).
2. Run it. The installer is not code-signed, so Windows SmartScreen may warn: choose **More info > Run anyway**.
3. Open **Japanophile MCP** from the Start menu.

That is the whole workstation: web interface, backend and the full vocabulary database.

**Only want the tools inside Claude Desktop (Windows)?** This registers the `.mcpb` bundle, without the app and without the large vocabulary database:

```powershell
irm https://github.com/sandraschi/japanophile-mcp/releases/latest/download/install.ps1 | iex
```

The older v0.3.1 `.mcpb` does not start in Claude Desktop; replace it. More: [INSTALL.md](INSTALL.md). Running from source, ports and building: [docs/DEVELOPMENT.md](docs/DEVELOPMENT.md).

## Stage 1: MCP tools

Nine tools (eight portmanteau plus `japanophile_help`), dialogic returns, seeds in `assets/seed/`, learning corpora in `data/` (committed). Deliberately thin on the MCP side by design - this repo is primarily a human webapp (quizzes, games, reading), MCP tools are the agent-facing afterthought, not the product. `vocab`, `jp_utils`, and `remember` were added 2026-09-14 to close the gap against narrower competing MCP servers (Jisho MCP, JLPT Study MCP, Japan Utils MCP, Ayaka, Potto Japan) - see [reports/quality-japanophile-mcp-2026-09-14.md](reports/quality-japanophile-mcp-2026-09-14.md):

| Tool | Operations | Data |
|---|---|---|
| `kanji` | lookup, search, by_jlpt, by_grade, by_radical, random | assets/seed/kanji_database.db (13,108 kanji) |
| `jlpt` | next, answer, progress | assets/seed/jlpt_questions.db (600 Q + options) |
| `vocab` | search (400k vocab + jmdict), by_jlpt, **examples** (278k example sentences) | data/kanji.db (~135MB, vendored) |
| `knowledge` | list, get - **collection=culture** (31 pages) or **collection=language** (grammar/vocab/keigo/exams, 11 pages) | assets/knowledge/japan/*.html, assets/language/*.html |
| `jp_utils` | kana_convert (hiragana/katakana/romaji), era_to_year, year_to_era | pure Python — Hepburn table + Meiji-Reiwa era table |
| `remember` | streak, due (missed-question queue) | data/progress.db `answers` table (same store `jlpt/answer` writes) |
| `crossconnect` | speak, library_search, media_search | proxies speech-mcp/calibre-mcp/plex-mcp REST APIs (2026-09-15, see Crossconnects below) |
| `webapp_ops` | get_ui_map, tour_page, demo_webapp, diagnose_webapp | steers this repo's own webapp from `webapp/public/ui-map.json` (14 routes, phase-1 static receipts, port of the learnbot-mcp pilot 2026-10-16) |
| `japanophile_help` | tool + data status | - |

No structured `grammar` tool: the fleet has no vendored JLPT-graded grammar-point database (unlike Ayaka/Potto Japan), and Makino/Tsutsui's grammar dictionaries are copyrighted — fabricating one would violate the no-fake-data standard. `knowledge(collection=language)` exposes the real vendored grammar prose page instead.

Client config for a source checkout (adapt the path):

```json
{ "mcpServers": { "japanophile-mcp": {
  "command": "uv",
  "args": ["run", "--directory", "D:\\Dev\\repos\\japanophile-mcp",
           "python", "-m", "japanophile_mcp.server"] } } }
```

## Stage 2: webapp

Fourteen sidebar pages (`webapp/public/ui-map.json`) plus the Learn page at `/learn`. Playwright e2e + screenshot automation in `webapp/e2e/`.

### Webapp (for demo-vid and docs)

| Page | Purpose |
|------|---------|
| **Dashboard** | Backend health, KPI cards for kanji seed, JLPT question bank, and knowledge page count; surfaces fetch hints when large DBs are missing |
| **Learn** (`/learn`, not in the sidebar) | Kanji lookup and search, JLPT quiz with scored sessions, vocabulary search |
| **Language** | Vendored study pages: grammar, vocabulary, keigo, exams, phonetics, writing |
| **Knowledge** | Browse and read vendored Japan culture articles (history, travel, food, manga, and related topics) as plain text |
| **Travel** | Static planning reference: flights, trains, buses, destinations, hazards, visas, insurance |
| **Diary** | Travel diary entries and study log |
| **Library** | Search calibre-mcp books and plex-mcp media through `crossconnect` |
| **Practice** | Embedded HTML/JS practice tools: flashcards, stroke order, JLPT tests, grammar and listening drills |
| **Chat** | Local LLM tutoring with the japanophile-expert skill loaded; routes answers through repo tools and knowledge pages (text today; voice via speech-mcp when connected) |
| **Skills** | View the japanophile-expert skill markdown used by Chat |
| **Tools** | One-click MCP tool runner (sample kanji lookup) for debugging and demos |
| **Apps** | Fleet apps hub |
| **Settings** | Ollama-compatible LLM endpoint and model selection for Chat |
| **Help** | Ports, tool list, and pointers to install docs |
| **Logs** | Sorted, filterable-style diagnostic view of backend health, database paths, and load errors from API probes |

Narrated tour script (two sentences per page, 3s pause between): [docs/demo-vid/narration.yaml](docs/demo-vid/narration.yaml). **demo-vid-mcp** loads it automatically for `demo_vid_generate(repo="japanophile-mcp")`.

**Preview:** draft PNGs + agent-made demo MP4 in [docs/screenshots/README.md](docs/screenshots/README.md).

## Inheritance

Learn tools (~15 html/js games), 31 knowledge pages, kanji/JLPT seeds vendored from ai-games-collection ([docs/INHERITANCE.md](docs/INHERITANCE.md)). Canonical home for Japanese learning; ai-games-collection keeps hanafuda/cho-han play with crosslinks.

## Crossconnects

- **local-llm-mcp** — Chat tutoring (wired).
- **speech-mcp** — TTS via `crossconnect(speak)` and the Know page's Listen button; proxied through `/api/crossconnect/speak.wav` so the browser never talks to speech-mcp's port directly (wired 2026-09-15).
- **calibre-mcp** — `crossconnect(library_search)`, Sandra's Japanese-literature/textbook/manga shelf by query or tag (wired 2026-09-15; client-side query filter works around an upstream bug — calibre-mcp's own `query` param is currently a no-op, see [reports/quality-japanophile-mcp-2026-09-14.md](reports/quality-japanophile-mcp-2026-09-14.md) follow-ups).
- **plex-mcp** — `crossconnect(media_search)`, Sandra's JP movies/anime by query and media_type (wired 2026-09-15; client-side type filter works around plex-mcp's `media_type` param currently being a no-op).
- **ai-games-collection** — canonical home for hanafuda/cho-han gameplay; this repo owns learning.
- **Voice Command Bus** - registered as a receiver (`japanophile` entity, direct route to `kanji`/`vocab`/`jlpt`/`knowledge`/`japanophile_help`) in `mcp-central-docs/config/voice_command_bus.yaml` + fleet-agent-mcp's `FLEET_SERVERS` (2026-09-15). The `/mcp` mount that blocked it was fixed 2026-12-29; the spoken path through fleet-agent has not been tested end to end since. See `mcp-central-docs/standards/VOICE_COMMAND_BUS.md` for the full pattern.
- Full crossconnect map: `mcp-central-docs/projects/japanophile-mcp/PHILE_PATTERN.md`. `library_search` and `media_search` also have a webapp page (Library).

## Roadmap

- Plan + Remember: travel planner APIs, diary, full SRS scheduler (today's `remember` tool is a missed-question queue, not SM-2/FSRS).
- **austrophile-mcp** as second -phile template.

Docs: [TOOLS](docs/TOOLS.md) - [CONFIGURATION](docs/CONFIGURATION.md) - [INSTALL](INSTALL.md) - [DEVELOPMENT](docs/DEVELOPMENT.md) - [CONTRIBUTORS](CONTRIBUTORS.md)
