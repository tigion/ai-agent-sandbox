# OpenCode TUI

Run [OpenCode](https://opencode.ai) v2 in an isolated Linux VM terminal using
[Apple container](https://github.com/apple/container).

## Files

| File                         | Description                                        |
| ---------------------------- | -------------------------------------------------- |
| `config.sh`                  | Sets the OpenCode container image name.            |
| `Dockerfile`                 | Defines how the OpenCode container image is built. |
| `run.sh`                     | Launches `opencode` inside the sandbox container.  |
| `plugins/sandbox-indicator/` | OpenCode v2 plugin to show the sandbox status.     |

## Mounts

| Host                                                       | Container                     | Mode       |
| ---------------------------------------------------------- | ----------------------------- | ---------- |
| Current directory                                          | `/workspace`                  | read-write |
| `~/.config/opencode`                                       | `/root/.config/opencode`      | read-only  |
| `~/.local/share/opencode-sandbox/<workspace-session-name>` | `/root/.local/share/opencode` | read-write |
| `~/.secrets/omlx`                                          | `/root/.secrets/omlx`         | read-only  |

The sandbox data directory is separate from the host's own OpenCode data and
isolated per workspace, so sessions do not mix across projects.

The following files must exist on the host (otherwise, comment them out in
`run.sh`):

- `~/.config/opencode/opencode.container.json` (passed via `OPENCODE_CONFIG`)
- `~/.secrets/omlx`

## Plugin: Sandbox indicator

This simple OpenCode v2 plugin shows whether OpenCode is running inside the
sandbox or directly on the host.

`run.sh` sets `APPLE_CONTAINER=1`. The plugin reads this variable and
displays the status in the prompt footer:

- `Sandbox`: running inside the container (success)
- `No Sandbox`: running directly on the host (warning)

### Install the plugin

Copy the plugin to the OpenCode v2 plugins folder:

```bash
mkdir -p ~/.config/opencode/plugins
cp -r plugins/sandbox-indicator ~/.config/opencode/plugins/
```
