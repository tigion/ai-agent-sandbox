# ai agent sandbox

Run an ai agent TUI/CLI inside an isolated Linux VM terminal using
[Apple container](https://github.com/apple/container).

| Tool                            | Description |
| ------------------------------- | ----------- |
| [opencode](https://opencode.ai) | ...         |

## Requirements

- Apple silicon Mac, macOS 26 or newer
- Bash 4.4+ (macOS ships 3.2, install a newer one with `brew install bash`)
- Apple container: `brew install container` (See <https://github.com/apple/container>)

## Setup

Build the tool specified image:

```bash
./build.sh <tool>            # build the image
./build.sh <tool> --update   # rebuild without layer cache
```

Make a everywhere available symlink for `run.sh`:

```bash
# ~/bin must be in your PATH
ln -s "$PWD/run.sh" ~/bin/sandbox
```

## Usage

Go to a project folder and run tool in the sandbox with:

```bash
sandbox <tool>              # start tool in the sandbox
sandbox <tool> --continue   # arguments are passed through to tool
```

Or direkt with `/path/to/ai-agent-sandbox/run.sh <tool>`.

The script starts the container system if it is not running and stops it
again afterwards, but only if it started it.

## Safety checks

`run.sh` refuses to start if the current directory is:

- your home directory or `/`
- not a git repository

## Tools

### opencode

#### Mounts

| Host                              | Container                     | Mode       |
| --------------------------------- | ----------------------------- | ---------- |
| current directory                 | `/workspace`                  | read-write |
| `~/.config/opencode`              | `/root/.config/opencode`      | read-only  |
| `~/.local/share/opencode-sandbox` | `/root/.local/share/opencode` | read-write |
| `~/.secrets/omlx`                 | `/root/.secrets/omlx`         | read-only  |

The sandbox data directory is separate from the host's own opencode data, so
sessions do not mix.

The following files must exist on the host or comment them out in `run.sh`:

- `~/.config/opencode/opencode.container.json` (passed via `OPENCODE_CONFIG`)
- `~/.secrets/omlx`

#### Plugin: Sandbox indicator

There is a simple opencode plugin that shows whether opencode is running
in the sandbox or directly on the host.

The opencode `run.sh` sets `OPENCODE_ENV=sandbox`. The plugin reads it and
shows a footer status on the screen:

- `Sandbox`: running inside the container
- `No Sandbox`: running directly on the host

Optional: Install the plugin:

```bash
mkdir -p ~/.config/opencode/plugins
cp -R sandbox-indicator ~/.config/opencode/plugins/
```
