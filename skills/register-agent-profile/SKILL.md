---
name: register-agent-profile
description: Use when the user wants another Claude Code or Codex subscription on this Mac, a named CLI login, or an alias for switching accounts.
---

# Register a subscription

Run `agent-profile add <claude|codex> <name>` with the user's chosen name.
For example, `agent-profile add claude studio` registers `claude-studio`.
The command is safe to repeat. Home Manager supplies it on PATH.

Verify the launcher with `type -a claude-studio` (substitute the actual name).
If an older shell alias takes precedence, check where it points before changing it.
Use the generated command in Herdr or a terminal. The user completes their own
first sign-in and can check it with `claude-studio auth status` or
`codex-studio login status`.

Each launcher selects its own profile directory under the user's home. Leave
credentials, conversation histories and the Home Manager-generated shell rc
in place when registering another account.
