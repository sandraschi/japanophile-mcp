# Development

For contributors. Users install from
[Releases](https://github.com/sandraschi/japanophile-mcp/releases/latest), see [INSTALL.md](../INSTALL.md).

## Run from source

Needs Git with Git LFS, uv, Node.js 20+ and just. The installer build also needs Rust with the MSVC build tools.

```powershell
git clone https://github.com/sandraschi/japanophile-mcp
cd japanophile-mcp
git lfs pull
uv sync --group dev
.\start.ps1
```

Opens http://127.0.0.1:11194 (HTTP API and MCP on 11193). MCP over stdio only:
`uv run python -m japanophile_mcp.server`.

To use a checkout in Claude Desktop, adapt the path:

```json
{ "mcpServers": { "japanophile-mcp": {
  "command": "uv",
  "args": ["run", "--directory", "D:\\Dev\\repos\\japanophile-mcp",
           "python", "-m", "japanophile_mcp.server"] } } }
```

## Ports

| Port | What |
|---|---|
| 11193 / 11194 | Backend and web UI of the source checkout |
| 11359 | Backend of the installed Windows app (`japanophile-mcp-native`), so both can run together |

Registered in `mcp-central-docs/operations/WEBAPP_PORTS.md`.

## Checks

```powershell
just lint
just typecheck
just test
```

In `webapp/`: `npx tsc --noEmit` and `npm run biome:ci`.

## Release

1. Set the version in `pyproject.toml`, `src/japanophile_mcp/__init__.py`, `mcpb/manifest.json`,
   `mcpb/pyproject.toml`, `webapp/package.json`, `native/Cargo.toml` and `native/tauri.conf.json`.
   After a dependency change run `uv lock` in `mcpb/` too: the bundle ships that lock file.
2. `just build-native` writes `dist/japanophile-mcp-<version>-setup.exe`. It tests the frozen backend over
   HTTP and stdio first.
3. `just mcpb-pack` writes `dist/japanophile-mcp-v<version>.mcpb` and starts it from a clean unpack.
   Copy it to `japanophile-mcp-<version>.mcpb` for the release.
4. Test the installer in Windows Sandbox:
   `pwsh ../mcp-central-docs/scripts/sandbox/test-installer.ps1 -Repo . -Version <version>`
5. `pwsh ../mcp-central-docs/scripts/check-release-gate.ps1 -Repo . -Local -Version <version>` must pass.
6. Add the build to [BUILD_LOG.md](../BUILD_LOG.md), tag, and create the GitHub release with all files at once.

`data/kanji.db` must be the real file, not a Git LFS pointer. The build script checks this.
