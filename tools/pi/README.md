# Pi TUI

Run [Pi](https://pi.dev/) in an isolated Linux VM terminal using
[Apple container](https://github.com).

## Files

| File         | Description                                        |
| ------------ | -------------------------------------------------- |
| `config.sh`  | Sets the OpenCode container image name.            |
| `Dockerfile` | Defines how the OpenCode container image is built. |
| `run.sh`     | Launches `opencode` inside the sandbox container.  |

## Mounts

| Host                  | Container                 | Mode       |
| --------------------- | ------------------------- | ---------- |
| Current directory     | `/workspace`              | read-write |
| `~/.pi-sandbox/agent` | `/root/.pi-sandbox/agent` | read-write |
| `~/.secrets/omlx`     | `/root/.secrets/omlx`     | read-only  |

The following files must exist on the host (otherwise, comment them out in
`run.sh`):

- `~/.secrets/omlx`
