/**
 * Shows whether Pi runs inside an Apple container.
 *
 * Adds a footer status: "Sandbox" (success color) when APPLE_CONTAINER=1
 * is set, "No Sandbox" (warning color) otherwise. The variable is set by
 * the sandbox launcher's `container run`; it is not provided by Apple.
 *
 * Install: copy to <agent dir>/extensions/ (default ~/.pi/agent/extensions/,
 * or $PI_CODING_AGENT_DIR/extensions/). Restart Pi.
 */

import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";

const SANDBOXED = process.env.APPLE_CONTAINER === "1";

const STATES = {
  sandbox: { icon: "\uf023", label: "Sandbox", color: "success" },
  host: { icon: "\uf13e", label: "No Sandbox", color: "warning" },
} as const;

const state = SANDBOXED ? STATES.sandbox : STATES.host;

export default function (pi: ExtensionAPI) {
  pi.on("session_start", async (_event, ctx) => {
    const text = `${state.icon} ${state.label}`;
    ctx.ui.setStatus("sandbox", ctx.ui.theme.fg(state.color, text));
  });
}
