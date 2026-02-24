# Repository Guidelines

## Project Structure & Module Organization

- `RainUtils/` is the addon root shipped to WoW.
- `RainUtils/RainUtils.toc` defines load order and metadata (interface version, dependencies).
- Gameplay/UI modules live in top-level Lua files: `main.lua`, `dcBuyout.lua`, and `gtfo.lua`.
- Vendored dependencies are in `RainUtils/Libs/` (`LibStub`, `LibSharedMedia-3.0`); treat these as external code.
- Static assets live in `RainUtils/media/` (for example, `Flat.tga`).
- Tooling/config files are at repo root: `flake.nix`, `.luacheckrc`, `.luarc.json`, `stylua.toml`, and `luals-check.lua`.

## Build, Test, and Development Commands

- `nix develop`: enter the development shell with Lua 5.1, `luacheck`, LuaLS, `stylua`, and `wow-lint`. Only do this if needed, most of the time the shell will already be loaded.
- `wow-lint <target>`: run the full quality gate (LuaCheck, LuaLS diagnostics with WoW API annotations, and Stylua check).
  - When `<target>` is a file, lsp checks for globals will _not_ be run! Use `wow-lint RainUtils` in that case.
  - Note: wow-lint might fail to find some globals used by the addon code that might actually be valid globals. Add these globals to `.luarc.json`.
  - You can look at the WoW UI source code at `$HOME/Documents/WoW SDK/".
- `luacheck <target>`: run lint-only checks during fast iteration.
- `stylua <target>`: format Lua files; use `stylua --check RainUtils` before submitting.

## Coding Style & Naming Conventions

- Target runtime: Lua 5.1.
- Use spaces with 2-space indentation; keep formatting consistent with `stylua.toml` (column width 180).
- Prefer feature-based module names and keep `.toc` load order intentional.
- Prefix addon-owned frame globals with `RainUtils_` (example: `RainUtils_gtfo`) to reduce name collisions.
- Avoid editing `RainUtils/Libs/` unless intentionally updating vendored libraries.

- Avoid excessive nil checks.
- Avoid unnecessary defensive guards.
- Avoid defensive fallbacks unless absolutely necessary.
- Do not create unnecessary utility functions that will only be used once or twice. Only lift logic out if it's > 20 LOC or extra complex. Try to keep the namespaces as clean as possible.
- Only add in fallbacks for stuff like SavedVariables db version handling.
- When updating code to work with the latest WoW API, make the least changes necessary.
- Do not edit code that does not need to be changed when making changes.

## Testing Guidelines

- No standalone unit/integration test suite exists yet.
- Baseline validation before a PR:
  1. Run `wow-lint RainUtils` and ensure it passes.
  2. Perform an in-game smoke test for the modified behavior/events.
- If `.toc` or module load order changes, confirm the addon loads cleanly with no startup Lua errors.

## Commit & Pull Request Guidelines

- `main` currently has no commit history to infer a project-specific format; use Conventional Commits (example: `fix: avoid duplicate auction buyout`).
- Keep commits scoped to a single concern.
- PRs should include:
  - a concise problem/solution summary,
  - verification notes (`wow-lint` output and in-game checks),
  - screenshots or short clips for visible UI behavior changes.
