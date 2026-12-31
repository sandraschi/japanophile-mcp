# CHANGELOG - japanophile-mcp

## [Unreleased]

- Security: `/apps/ensure` refuses app ids that lead out of the repos folder (`..`, a drive or a network path), so it can no longer start scripts from elsewhere.

## 0.4.0 (2026-12-29) - Windows installer

- New: Windows installer `japanophile-mcp-0.4.0-setup.exe` with web interface, backend and `kanji.db`.
  The app has its own backend port (11359), so it runs beside a source checkout.
- Fixed: the app stops its whole backend on exit and replaces one left by a crash (BUG-136), and
  starts on a PC without the Visual C++ runtime (BUG-139).
- Changed: the installed app keeps progress and settings in
  `%LOCALAPPDATA%\com.sandraschi.japanophile-mcp\data`; data of 0.3.1 is copied once.
- Fixed: the dashboard keeps trying until the backend is up. Practice drills use the configured backend.
- Fixed: the `.mcpb` contains the language pages, its own dependency list and a lock file
  (BUG-110, BUG-138). The published v0.3.1 bundle could not start.
- The backend exe also speaks MCP over stdio: `--stdio`.
- New: `GET /api/v1/request-log` lists recent requests (method, path, origin, status); the installer test uses it.
- Webapp formatted with Biome; pre-commit config with ruff and Biome.
- Fixed: log entries written in the same clock tick shared an id, and the Logs page
  skipped them while polling. Ids are now unique and increasing.
- Fixed: MCP over HTTP (`http://127.0.0.1:11193/mcp`) failed every session
  with "Session terminated". The mount now runs the FastMCP lifespan and no
  longer doubles the path (BUG-038). The fix was written 2026-09-15 but never
  merged. Regression test uses a real HTTP client: `tests/test_mcp_http_mount.py`.
- Fixed: in a clone without Git LFS content, vocab and example lookups crashed with
  "file is not a database". They now return the missing-data message and point to
  `git lfs pull`.
- CI: formatting fixed (red since October); pyright added as a gate.
- `__version__` and the HTTP app version report 0.4.0 instead of 0.3.1.
- Docs: page list, page counts, port and data settings match the code.

### Earlier in 0.4.0 (2026-10-16): webapp_ops pilot

- `webapp_ops` MCP tool (get_ui_map/tour_page/demo_webapp/diagnose_webapp,
  phase-1 static receipts) + `GET /api/ui-map` and `GET /api/webapp/diagnose`
  on the FastAPI bridge + authoritative `webapp/public/ui-map.json` (14
  sidebar routes, testids, tour presets). Sidebar NavLinks carry `nav-*`
  testids; Help > Technical has a Run diagnosis button hitting the new
  route. Verified: ruff check clean, 8 new tests pass. Port of the
  learnbot-mcp pilot (second repo).

## 0.3.1 (2026-09-13) - First GitHub release (MCPB)

- Webapp: fleet LLM settings/onboarding, Ollama inference test, Chat gate + proxy errors.
- Activity log API and Logs UI; Apps hub; user prefs (JLPT study level).
- Help and Travel tabbed planners (Shinkansen, buses, hazards, destinations, airlines).
- Kanji table loads full seed via `/api/kanji/all`; `/games/kanji-table.html` route fix.
- Know embed fixes; games static theme; compat kanji API expanded.
- Tests: logs, kanji table, LLM registry, user prefs (isolated data dir).

**Release asset:** `japanophile-mcp-v0.3.1.mcpb` only (NSIS installer unchanged from 0.3.0 build notes).

## 0.3.0 (2026-09-13) - Stage 3: installer + bundle shipped

- NSIS installer (Japanophile MCP_0.3.0_x64-setup.exe, 31.2MB): makensis via
  winget, PyInstaller sidecar 28.9MB verified frozen (health, kanji, 29
  knowledge pages, compat shim live from the exe), Tauri sidecar spawn with
  port-clear + health-poll + kill-on-exit. Smoke: silent install, app boot
  with window + live data from installed layout, silent uninstall, no orphans.
  Frozen-path support in db.py (sys._MEIPASS roots, exe-side data dir).
- .mcpb bundle (japanophile-mcp.mcpb, 7.8MB, 44 files): manifest 0.3.0,
  fresh-copy src, seeds + 29 knowledge pages + skill bundled, prompts
  3043/4000 words + 101 real tool-run examples (gen_examples.py), zero
  forbidden content, bundle-tested standalone (extract + kanji/knowledge live).
- Version unified at 0.3.0 (pyproject, webapp, Tauri, manifest, __init__).

## 0.2.0 (2026-09-13) - Stage 2: webapp + Tauri scaffold

- FastAPI HTTP bridge (11193): REST for kanji/jlpt/vocab/knowledge/help,
  static /games /know /skills, /mcp mount, open CORS. Compat shim
  (compat.py) serving old games-backend shapes so vendored games run
  unmodified (kanji/search, kanji/all, kanji/compounds, vocabulary,
  vocab/jlpt, examples/search, jlpt/questions + submit-answers).
- React 19 + Vite + TS + Tailwind webapp (11194): Dashboard KPIs + data
  status, Learn (kanji/quiz/vocab), Know (29 pages), Games (iframe tabs),
  Chat (local LLM + japanophile-expert system prompt), Skills, Tools,
  Settings (LLM endpoint/model), Help, Logs. tsc + Biome + vite build green.
- Playwright e2e 8/8 + 5 screenshots (docs/screenshots + README Preview).
  Lessons: dev-stack webServer owns backend+vite (tool shells reap orphans);
  never proxy frontend route prefixes (/games /know /skills shadowed the SPA).
- Ports moved 11191/11192 -> 11193/11194: open-webui Docker container
  squats 11191 on this box (registry-marked, do not assign).
- Tauri scaffold (native/): sidecar spawn/kill/health-poll, capabilities,
  hinomaru placeholder icons, just build-sidecar/build-native, BUILD_LOG.md.
  cargo check green (2 real E0308s fixed). NSIS build needs makensis +
  sidecar exe -> Stage 3. .mcpb (prompts 3-4-100) -> Stage 3.

## 0.1.0 (2026-09-13) - Stage 1: MCP server + inheritance

- Scaffold to fleet gate: .gitignore-first, pyproject (fastmcp>=3.4.4), justfile
  (bootstrap/lint/fix/typecheck/test/serve/fetch-data), start.ps1 + start.bat,
  .env.example, CI (windows-latest: ruff, format-check, pytest).
- Five MCP tools, dialogic returns: kanji (lookup/search/by_jlpt/by_grade/
  by_radical/random), jlpt (next/answer/progress with data/progress.db),
  vocab (400k + jmdict search, by_jlpt; graceful without big DB),
  knowledge (list/get over 29 vendored pages), japanophile_help (status).
- Inheritance vendored from ai-games-collection: kanji_database.db (13,108
  kanji), jlpt_questions (600 Q + 2,400 options), ~15 html/js learning games,
  29 japan/ knowledge pages, README_JAPANESE.md + kanji-learning-suite.md.
- Big-DB policy: kanji.db (135MB), wakan_vocab.json (33MB), edict2.gz fetched
  via scripts/fetch_data.ps1, gitignored, tools degrade with fetch hint.
- Docs: README, INSTALL, TOOLS, CONFIGURATION, INHERITANCE, PRD, TODO,
  skills/japanophile-expert/SKILL.md, glama.json, llms.txt.
- Ports 11191/11192 claimed (backend/frontend).
- Working title weeaboo retired to joke status; listings use japanophile-mcp.
