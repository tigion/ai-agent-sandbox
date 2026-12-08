# Pi TUI

Run [Pi](https://pi.dev/) in an isolated Linux VM terminal using
[Apple container](https://github.com/apple/container).

## Files

| File                              | Description                                  |
| --------------------------------- | -------------------------------------------- |
| `config.sh`                       | Sets the Pi container image name.            |
| `Dockerfile`                      | Defines how the Pi container image is built. |
| `run.sh`                          | Launches `pi` inside the sandbox container.  |
| `extensions/sandbox-indicator.ts` | Pi extension to show the sandbox status.     |

## Mounts

| Host                                                       | Container                  | Mode       |
| ---------------------------------------------------------- | -------------------------- | ---------- |
| Current directory                                          | `/workspace`               | read-write |
| Temp copy of `~/.pi/agent` (auth, extensions, models, ...) | `/root/.pi-agent`          | read-write |
| `~/.pi/agent/sessions-sandbox/<workspace-session-name>`    | `/root/.pi-agent/sessions` | read-write |
| `~/.secrets/omlx`                                          | `/root/.secrets/omlx`      | read-only  |

The config directory is copied to a temporary location so that Pi has a
writable config inside the container without modifying the host config.
The sessions directory is isolated per workspace to prevent cross-project
session leakage.

The following files must exist on the host (otherwise, comment them out in
`run.sh`):

- `~/.secrets/omlx`

## Extension: Sandbox indicator

This simple Pi extension shows whether Pi is running inside the sandbox or
directly on the host.

`run.sh` sets `APPLE_CONTAINER=1`. The extension reads this variable and
displays the status in the prompt footer:

- `Sandbox`: running inside the container (success)
- `No Sandbox`: running directly on the host (warning)

### Install the extension

Copy the extension to the Pi extensions folder:

```bash
mkdir -p ~/.pi/agent/extensions
cp -r extensions/sandbox-indicator.ts ~/.pi/agent/extensions/
```
