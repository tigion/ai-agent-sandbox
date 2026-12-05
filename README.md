# AI Agent Sandbox

Run an AI agent TUI/CLI inside an isolated Linux VM using
[Apple container](https://github.com/apple/container).

> [!WARNING]
> Work in progress and based on my personal needs. The sandbox is not yet fully
> tested and may contain bugs. Use at your own risk.
>
> The workspace is mounted read-write, so the agent can modify or delete
> project files. The `.git/` directory is mounted read-only by default so the
> agent cannot plant hooks or change config that git would later run on your
> host. As a consequence, the agent **cannot commit**. Pass `--no-git-protect`
> to allow it.

## Basic concept

Run the agent inside a lightweight Linux VM instead of directly on your Mac. The
workspace is mounted read-write into the container, so the agent can work on
your project files while the rest of your host system stays out of its reach.

```bash
container run --rm --interactive --tty \
  --mount "type=bind,source=$PWD,target=/workspace" \
  <tool-image> \
  <tool>
```

## Features

- Each tool runs in its own lightweight Linux VM.
- Mounts the current directory read-write into the container.
- Mounts `.git/` read-only on top of the workspace (can be disabled).
- Custom mounts: additional configs or data can be mounted read-only or
  read-write per tool.
- Automatically starts the container system if it is not running and stops it
  afterward (only if the script started it).
- Safety checks: refuses to start if the current directory is your home
  directory or `/`. By default it must also be a git repository (this check can
  be disabled).

### Tools

| AI Agent                    | Description               |
| --------------------------- | ------------------------- |
| [OpenCode](tools/opencode/) | Run OpenCode in a sandbox |
| [Pi](tools/pi/)             | Run Pi in a sandbox       |

## Limitations

- The workspace is read-write: the agent can modify or delete project files.
- Mounted secrets are readable by the agent.
- The container has full network access (needed for package installs, API
  calls, etc.). No network isolation is applied.
- The `.git/` protection only applies to a `.git` _directory_. In git worktrees
  and submodules `.git` is a file that points elsewhere, so nothing is
  protected.
- The `.git/` protection relies on Apple container applying a read-only mount
  on top of the read-write workspace mount.

## Requirements

- Apple silicon Mac with macOS 26 or newer
- Bash 4.4+ (macOS ships with 3.2; install a newer version via
  `brew install bash`)
- Apple container: `brew install container`
  (see [apple/container](https://github.com/apple/container))

## Setup

1. Clone or download this repository.

2. Create a symlink for `sandbox.sh`:

   ```bash
   mkdir -p ~/bin   # ~/bin must be in your PATH
   ln -s "$PWD/sandbox.sh" ~/bin/sandbox
   ```

3. Add a tool configuration under `tools/<tool>/` _(documentation coming
   soon)_.

4. Build the base and tool-specific images:

   ```bash
   ./build.sh <tool>
   ./build.sh <tool> --update   # rebuild without layer cache
   ```

5. Optional: install the sandbox indicator (see tool-specific README).

## Usage

```bash
sandbox [options] <tool> [args...]
```

Run it from the root of a git repository, or pass `--no-git-check` for any other
folder. The home directory and `/` are always refused.

| Option             | Description                                     |
| ------------------ | ----------------------------------------------- |
| `--shell`          | Start an interactive shell instead of the tool. |
| `--no-git-check`   | Allow running outside a git repository.         |
| `--no-git-protect` | Mount `.git` read-write (default: read-only).   |
| `--help`           | Show usage information.                         |

Options go **before** the tool name; everything after it goes to the tool.

Examples:

```bash
sandbox opencode                    # start opencode in the sandbox
sandbox opencode --continue         # pass arguments to opencode
sandbox --no-git-check opencode     # allow a directory without .git
sandbox --no-git-protect opencode   # allow the agent to modify .git
```

> [!CAUTION]
> `--no-git-protect` lets the agent change hooks and config that git runs on
> your host, and rewrite history (commits, branches).

`sandbox` is the symlink to `sandbox.sh` from the setup step. Without it, use
the full path: `/path/to/ai-agent-sandbox/sandbox.sh opencode`.
