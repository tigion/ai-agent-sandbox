import { Plugin } from "@opencode/plugin/tui"

const SANDBOXED = process.env.OPENCODE_ENV === "sandbox"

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
