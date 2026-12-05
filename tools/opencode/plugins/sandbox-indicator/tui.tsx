/**
 * Shows whether OpenCode runs inside an Apple container.
 *
 * Adds a prompt footer status: "Sandbox" (success color) when APPLE_CONTAINER=1
 * is set, "No Sandbox" (warning color) otherwise. The variable is set by
 * the sandbox launcher's `container run`; it is not provided by Apple.
 *
 * Install: copy the sandbox-indicator directory with the tui.tsx file to
 * ~/.config/opencode/plugins/. Restart OpenCode.
 */

import { Plugin } from "@opencode/plugin/tui"

const SANDBOXED = process.env.APPLE_CONTAINER === "1"

const STATES = {
  sandbox: { icon: "\uf023", label: "Sandbox", tone: "success" },
  host: { icon: "\uf13e", label: "No Sandbox", tone: "warning" },
} as const

const state = SANDBOXED ? STATES.sandbox : STATES.host

export default Plugin.define({
  id: "local.sandbox-indicator",

  setup({ theme, ui }) {
    const color = theme.text.feedback[state.tone].base

    return ui.slot({
      // append: "home.footer.status",
      append: "prompt.footer.status",
      render: () => (
        <text fg={color}>{`${state.icon} ${state.label}`}</text>
      ),
    })
  },
})
