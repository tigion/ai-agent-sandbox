# AI Agent Sandbox

Run an AI agent TUI/CLI inside an isolated Linux VM terminal using [Apple
container](https://github.com/apple/container).

> [!WARNING]
> Work in progress and based of my personal needs. The sandbox is not yet fully
> tested and may contain bugs. Use at your own risk.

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

Navigate to a project folder and run `sandbox <tool>` to start the tool in the
sandbox. The current directory is mounted read-write into the container.

```bash
sandbox <tool>              # start tool in the sandbox
sandbox <tool> --continue   # arguments are passed through to the tool
```

Or run it directly via `/path/to/ai-agent-sandbox/sandbox.sh <tool>`.
