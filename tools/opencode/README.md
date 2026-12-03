# OpenCode

Run [OpenCode](https://opencode.ai) v2 in an isolated Linux VM terminal using
[Apple container](https://github.com/apple/container).

## Files

| File                 | Description                                        |
| -------------------- | -------------------------------------------------- |
| config.sh            | Sets the OpenCode container image name.            |
| Dockerfile           | Defines how the OpenCode container image is built. |
| run.sh               | Launches `opencode` inside the sandbox container.  |
| `sandbox-indicator/` | OpenCode v2 plugin to show sandbox status.         |

## Mounts

| Host                              | Container                     | Mode       |
| --------------------------------- | ----------------------------- | ---------- |
| current directory                 | `/workspace`                  | read-write |
| `~/.config/opencode`              | `/root/.config/opencode`      | read-only  |
| `~/.local/share/opencode-sandbox` | `/root/.local/share/opencode` | read-write |
| `~/.secrets/omlx`                 | `/root/.secrets/omlx`         | read-only  |

The sandbox data directory is separate from the host's own OpenCode data, so
sessions do not mix.

The following files must exist on the host or comment them out in `run.sh`:

- `~/.config/opencode/opencode.container.json` (passed via `OPENCODE_CONFIG`)
- `~/.secrets/omlx`

## Plugin: Sandbox indicator

There is a simple OpenCode v2 plugin that shows whether OpenCode is running
in the sandbox or directly on the host.

The OpenCode `run.sh` sets `OPENCODE_ENV=sandbox`. The plugin reads it and
shows a status on the prompt footer:

- `Sandbox`: running inside the container (green)
- `No Sandbox`: running directly on the host (orange)

### Install the plugin

Copy the plugin to the OpenCode v2 plugins folder:

```bash
mkdir -p ~/.config/opencode/plugins
cp -R sandbox-indicator ~/.config/opencode/plugins/
```
