# Environment: NixOS

You are running on **NixOS** (Linux). Use Nix flakes for all development environments.

## Project Setup Workflow

When working on a project, check for tooling in this order:

1. **Nix Flake** (`flake.nix` in project root)
   - If present: `nix develop` (or `nix develop --profile .#default` for persistence)
   - Run commands via `nix develop -c bash -c "..."` or work inside the shell
   - Never assume npm/node/python/etc. are globally available

2. **Devshell (direnv)** 
   - Check for `.envrc` — if present, direnv should auto-enter the environment
   - Check for `default.nix` or legacy `shell.nix`

3. **No Nix files found?**
   - Look at what the project needs (check `package.json`, `Makefile`, etc.)
   - Use `nix-shell -p` for one-off needs, or suggest adding a `flake.nix`
   - Still prefer nix-managed environments over system packages

## Nix Commands

```bash
# Dev environments
nix develop                          # enter flake devShell
nix develop -c cmd args             # run command directly
nix develop --profile .#default     # persistent profile

# Building
nix build .#<attr>                  # build specific output
nix flake check                      # run all checks

# Utilities
nix flake update                     # update lock file
direnv allow                         # authorize direnv for project
```

## Project Indicators - not a exhaustive list

| File | Tool |
|------|------|
| `flake.nix` | Nix flake (use `nix develop`) |
| `.envrc` | Direnv (auto-enters shell) |
| `default.nix` | Legacy nix |
| `package.json` | Node.js (prefer nix env) |
| `Makefile` | Traditional build |
| `Cargo.toml` | Rust |
| `go.mod` | Go |
| `*.cabal`, `stack.yaml` | Haskell |

## Key Paths

- Home: `~` = `/home/lk`
- Repos: `~/repos`

# Herdr

Herdr is a terminal window the user has open on this machine. You are only inside it if
`$HC_TERMINAL_ID` is set in your shell (check with `printenv HC_TERMINAL_ID`). If it is
unset or empty, you are NOT in Herdr, even though Herdr may be open elsewhere. That is
the case for agents run by Paseo (`$PASEO_AGENT_ID` is set): do not claim to be in
Herdr, do not load `herdr-core`, and use your harness's normal background mechanisms.

The rest of this section applies only when `$HC_TERMINAL_ID` is set.

You are in Herdr: your terminal is a pane in the user's Herdr window, next to their
other panes and agents. Load the `herdr-core` skill at the start and use it whenever it
fits, not only when asked.

Run background and long-running work in Herdr panes (via `hc`), not your harness's own
background mechanism, so the user can watch it in their window. This covers dev
servers, watchers, builds, long test runs and sub-agents. In Claude Code that means
using Herdr instead of Bash `run_in_background`, the Monitor tool and Agent-tool
subagents; elsewhere it replaces shell `&`, `nohup` and tmux. Commands that finish
quickly still run in the foreground as usual.

Only type into another pane or agent when the user asks you to; reading is fine.
