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
- `luacheck <target>`: run lint-only checks during fast iteration.
- `stylua <target>`: format Lua files; use `stylua --check RainUtils` before submitting.

## Coding Style & Naming Conventions
- Target runtime: Lua 5.1.
- Use spaces with 2-space indentation; keep formatting consistent with `stylua.toml` (column width 180).
- Prefer feature-based module names and keep `.toc` load order intentional.
- Prefix addon-owned frame globals with `RainUtils_` (example: `RainUtils_gtfo`) to reduce name collisions.
- Avoid editing `RainUtils/Libs/` unless intentionally updating vendored libraries.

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
