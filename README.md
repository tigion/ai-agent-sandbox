# opencode sandbox

Run [opencode](https://opencode.ai) inside an isolated Linux VM using
[Apple container](https://github.com/apple/container), plus a TUI plugin that
shows whether opencode is running in the sandbox or directly on the host.

## Requirements

- Apple silicon Mac, macOS 26 or newer
- Bash 4.4+ (macOS ships 3.2, install a newer one with `brew install bash`)
- Apple container: `brew install container` (See <https://github.com/apple/container>)

## Setup

Build the image:

```bash
./build.sh            # build the image
./build.sh --update   # rebuild without layer cache
```

Install the plugin (opencode loads it automatically):

```bash
mkdir -p ~/.config/opencode/plugins
cp -R sandbox-indicator ~/.config/opencode/plugins/
```

Optional: make the `run.sh` available everywhere.

```bash
ln -s "$PWD/run.sh" ~/bin/opencode-sandbox   # ~/bin must be in your PATH
```

## Usage

Run from the root of a git repository:

```bash
/path/to/opencode-sandbox/run.sh              # start opencode in the sandbox
/path/to/opencode-sandbox/run.sh --continue   # arguments are passed through to opencode
```

Or, if you created the symlink:

```bash
opencode-sandbox
opencode-sandbox --continue
```

The script starts the container system if it is not running and stops it
again afterwards, but only if it started it.

## What gets mounted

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

## Safety checks

`run.sh` refuses to start if the current directory is:

- your home directory or `/`
- not a git repository

## Sandbox indicator

`run.sh` sets `OPENCODE_ENV=sandbox`. The plugin reads it and shows a footer
status on the home screen:

- `Sandbox`: running inside the container
- `No Sandbox`: running directly on the host

## Files

| File                | Purpose                                   |
| ------------------- | ----------------------------------------- |
| `run.sh`            | start opencode in the sandbox             |
| `build.sh`          | build the container image                 |
| `lib.sh`            | shared helpers (container system, checks) |
| `Dockerfile`        | image definition                          |
| `sandbox-indicator` | opencode TUI plugin                       |
