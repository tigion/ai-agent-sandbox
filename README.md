# ai agent sandbox

Run an ai agent TUI/CLI inside an isolated Linux VM terminal using
[Apple container](https://github.com/apple/container).

## Features

- Isolated Linux VM terminal
- Mounts current directory read-write into the container
- User specified: Mounts additional configs or extra data read-only
  or read-write into the container
- The script starts the container system if it is not running and stops it
  again afterwards, but only if it started it.
- Safety checks: refuses to start if the current directory is your home
  directory or `/`, or not a git repository.

### Tools

| AI Agent                     | Description               |
| ---------------------------- | ------------------------- |
| [opencode](/tools/opencode/) | run OpenCode in a sandbox |

## Requirements

- Apple silicon Mac, macOS 26 or newer
- Bash 4.4+ (macOS ships 3.2, install a newer one with `brew install bash`)
- Apple container: `brew install container` (See <https://github.com/apple/container>)

## Setup

1. Clone or download this repository.

2. Create a symlink for `sandbox.sh`:

   ```bash
   # ~/bin must be in your PATH
   ln -s "$PWD/sandbox.sh" ~/bin/sandbox
   ```

3. Add a tool configuration under `tools/<tool>/`.

   - Description follows later.

4. Build the base and tool specified image:

   ```bash
   ./build.sh <tool>            # build the image
   ./build.sh <tool> --update   # rebuild without layer cache
   ```

   - `--update` rebuilds the image to keep the sandbox up-to-date.

## Usage

Go to a project folder and run `sanbox <tool>` to start the tool in the
sandbox. The current directory is mounted writable into the container.

```bash
sandbox <tool>              # start tool in the sandbox
sandbox <tool> --continue   # arguments are passed through to tool
```

Or direkt with `/path/to/ai-agent-sandbox/sandbox.sh <tool>`.
