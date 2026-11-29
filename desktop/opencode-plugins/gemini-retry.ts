import { Plugin } from "@opencode/plugin"

export default Plugin.define({
  id: "gemini-quota-retry",
  setup: async (ctx) => {
    await ctx.session.hook("retry", (event) => {
      const msg = event.error.message || ""
      if (/free_tier_input_token_count|generate_content_free_tier|exceeded your current quota/i.test(msg)) {
        const match = msg.match(/Please retry in\s+([0-9.]+)\s*s/i)
        const retrySeconds = match ? parseFloat(match[1]) : 15
        const delayMs = Math.ceil(retrySeconds * 1000)

        event.decision = {
          retry: true,
          delay: delayMs,
        }
      }
    })
  },
})
