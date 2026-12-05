# AI Agent Sandbox

Run an AI agent TUI/CLI inside an isolated Linux VM terminal using [Apple
container](https://github.com/apple/container).

> [!WARNING]
> Work in progress and based of my personal needs. The sandbox is not yet fully
> tested and may contain bugs. Use at your own risk.
>
> The workspace is mounted read-write, so the agent can modify or delete
> project files including the `.git/` directory. The sandbox does **not**
> protect against deleting the project or manipulating git history.

## Basic concept

Isolate the AI agent from your host system by running it inside a Linux VM with
Apple container. The workspace is mounted read-write into the container, so the
agent can work directly on your project files without risking your host system.

```bash
container run --rm --interactive --tty \
  --mount "type=bind,source=$PWD,target=/workspace" \
  opencode-sandbox-image \
  opencode
```

## Features

- Isolated Linux VM terminal.
- Mounts the current directory read-write into the container.
- Custom mounts: mounts additional configs or extra data read-only or
  read-write into the container.
- Automatic starts the container system if it is not running and stops it
  afterward (only if started by the script).
- Safety checks: refuses to start if the current directory is your home
  directory, `/`, or not a Git repository.
- Full network access inside the container (needed for package installs, API
  calls, etc.). No network isolation is applied.

### Tools

| AI Agent                     | Description               |
| ---------------------------- | ------------------------- |
| [OpenCode](/tools/opencode/) | Run OpenCode in a sandbox |
| [Pi](/tools/pi/)             | Run Pi in a sandbox       |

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
   # ~/bin must be in your PATH
   ln -s "$PWD/sandbox.sh" ~/bin/sandbox
   ```

3. Add a tool configuration under `tools/<tool>/` _(documentation coming
   soon)_.

4. Build the base and tool-specific images:

   ```bash
   ./build.sh <tool>            # build the image
   ./build.sh <tool> --update   # rebuild without layer cache
   ```

   - `--update` rebuilds the image to keep the sandbox up to date.

## Usage

```bash
sandbox [--no-git] <tool> [args...]
```

Run it from the root of a git repository, or pass `--no-git` for any other
folder. The home directory and `/` are always refused.

| Option     | Description                             |
| ---------- | --------------------------------------- |
| `--no-git` | Allow running outside a git repository. |

Options go **before** the tool name; everything after it goes to the tool.

Examples:

```bash
sandbox opencode              # start opencode in the sandbox
sandbox opencode --continue   # pass arguments to opencode
sandbox --no-git opencode     # allow a directory without .git
```

`sandbox` is the symlink to `sandbox.sh` from the setup step. Without it, use
the full path: `/path/to/ai-agent-sandbox/sandbox.sh opencode`.
