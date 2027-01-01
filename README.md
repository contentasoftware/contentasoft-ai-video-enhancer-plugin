# AI Video Enhancer Studio plugin

**Windows 10/11 only.** There is no Mac or Linux version: on a Mac or Linux machine the plugin installs, but its
server cannot start.

Use **AI Video Enhancer Studio** from your AI agent on your Windows PC: stabilizing, denoising, old-tape restoration, upscaling and frame-rate conversion of videos on any Windows PC (NVIDIA RTX for AI upscaling). You ask in plain words and the
agent does the work on files on your computer. It works with any agent that runs local MCP servers: Cursor,
Claude Code, Codex, VS Code, Windsurf and others.

## Ask your agent

- "Clean up and upscale the old family videos I copied from VHS tapes."
- "Steady this shaky GoPro clip."
- "Make a before-and-after video so I can see the difference."

AI Video Enhancer Studio also works without an agent: open it from the Start menu and work in its own window.

## Price and trial

- $129 to buy once, or subscribe. Prices: https://www.contenta-software.com/aivideoenhancer/buy.php?utm_source=mcp&utm_medium=agent&utm_campaign=plugin
- The free trial has no end date: the first 5 full exports per PC are clean and full resolution, later ones are watermarked and capped at 1280x720; 10-second clips (`--clip`) stay free. `aivideoenhancer status` shows how many full exports are left. A licence removes the limits.
- After buying, the licence key arrives by email. Once the app is installed and connected, your agent can call `register_license` with the purchase email and key in chat; you can also enter them on AI Video Enhancer Studio's Register page or run `aivideoenhancer register <email> <key>` in a terminal.

**Lines about the price in answers.** The plugin's commands, its skill and the app's own tools can add a line about the price or the licence of AI Video Enhancer Studio to an answer. Where and when:

- When you use the trial, a command can explain the export limits and give the price, purchase link and registration step together. Registered customers receive no purchase offer. A command gives at most one offer per job and none if the licence status is unknown. For `/contentasoft-ai-video-enhancer:whats-in-this-video`, inspection alone gives no offer. You must ask for a converted copy first. Where the app's tools are missing, a command gives the free download link once (none to someone without a Windows PC), and never says that a licence is needed to keep using the app.
- The skill: on the trial, before a batch or a long job, the agent tells you how many full exports are left and that a licence removes the watermark and the 1280x720 cap, with a link to the buy page.
- The app: a tool result that came out watermarked or capped carries one trial notice with the buy link (newer app versions also name the price). `get_license_status` returns the trial state and can include the buy link and the price.
- With a licence, the skill and the app add none of these.
- Where the app or its tools are not available (a chat in a browser or on a phone, a cloud session, a Mac or Linux), the skill first helps with the tools the agent has there, then may add once, when the app fits what you need, what is free and the download link, with no price. It gives no link to someone without a Windows PC.

## Commands

- `/contentasoft-ai-video-enhancer:rescue-old-tape`: Rescue an old tape (free 10-second before/after first).
- `/contentasoft-ai-video-enhancer:steady-shaky-video`: Steady a shaky video (free 10-second before/after first).
- `/contentasoft-ai-video-enhancer:whats-in-this-video`: Show me what is in this video.

## Install

**Claude Code** (Windows): two commands, typed inside Claude Code. This repository is its own one-plugin
marketplace, named after the repository:

```
/plugin marketplace add contentasoftware/contentasoft-ai-video-enhancer-plugin
/plugin install contentasoft-ai-video-enhancer@contentasoft-ai-video-enhancer-plugin
```

From a terminal the same is `claude plugin marketplace add contentasoftware/contentasoft-ai-video-enhancer-plugin` and `claude plugin install contentasoft-ai-video-enhancer@contentasoft-ai-video-enhancer-plugin`.
Cowork and the Claude.ai directory: install **AI Video Enhancer Studio** from the directory once it is listed.

**Cursor, Claude Desktop, VS Code, Codex and other MCP clients** (`mcpServers` JSON):
`"ai-video-enhancer": { "command": "cmd", "args": ["/c", "npx", "-y", "@contentasoft/ai-video-enhancer-mcp"] }` (needs Node.js 18+), or,
once the app is installed, `"ai-video-enhancer": { "command": "aivideoenhancer", "args": ["serve"] }` with no Node.js at all.
Client-by-client instructions: https://www.npmjs.com/package/@contentasoft/ai-video-enhancer-mcp

## What you need

- Windows 10 or 11 with **AI Video Enhancer Studio** installed. It has a free trial: https://www.contenta-software.com/aivideoenhancer/download.php?utm_source=mcp&utm_medium=agent&utm_campaign=plugin
  (if it is not installed yet, the `get_started` tool gives the agent the download link and the steps).
- Nothing else for the Claude Code plugin: its launcher is a Windows batch file (`server/launch.cmd`) that starts the
  app's own MCP server. Node.js is not required; only the `npx` route for other clients needs it.
- An agent that runs on that computer. Browser chat apps cannot start local programs, so they cannot use these
  tools.

## What is included

- **MCP server** `ai-video-enhancer` with the tools `enhance_video`, `try_video_fix`, `rescue_old_tape`, `get_file_info`, `get_status`, `list_presets`, `list_formats`, `get_license_status`, `register_license`. Each tool
  says whether it only reads files, writes new files, may overwrite files, or uses the internet.
- **Skill** `contenta-video-enhancer`: how and when the agent should use those tools and the `aivideoenhancer` command line.
- **Commands** in `commands/`: `rescue-old-tape.md`, `steady-shaky-video.md`, `whats-in-this-video.md`.

## For developers

- Windows 10 and 11, 64-bit only. There is no macOS or Linux version.
- `aivideoenhancer` never waits for input or shows a dialog, so it runs unattended from Task Scheduler or a script.
  A nightly run with `--skip-existing` enhances only the videos that have no output yet:

  ```
  schtasks /create /tn "AI Video Enhancer Studio nightly" /sc daily /st 02:00 /tr "aivideoenhancer batch D:\Tapes -o D:\Restored --preset old_video_restoration --skip-existing"
  ```
- Every command takes `--json` and prints one JSON object on stdout (logs go to stderr): `success`, `exitCode`, `error`, `warnings`, `errors` and `outputs`, plus the trial fields when they apply. Add `--progress` for one `{"type":"progress",...}` line per finished file before that object.
- Exit codes: 0 done · 1 unexpected error · 2 invalid arguments · 3 input not found or unreadable · 4 some items failed (the others are written) · 5 nothing succeeded · 6 the licence or trial refused the run · 130 cancelled. The four ContentaSoft command lines share this table.
- The skill (`skills/contenta-video-enhancer/SKILL.md`) tells the agent which commands to use.

## Full CLI and MCP reference

Every `aivideoenhancer` command, option and exit code, the JSON output and every MCP tool with its parameters:

- Command line: https://github.com/brunojanvier77/ContentaSoft/blob/main/ai-video-enhancer/cli.md
- MCP server: https://github.com/brunojanvier77/ContentaSoft/blob/main/ai-video-enhancer/mcp-server.md

## Privacy

- Videos are enhanced locally on this PC (stabilize, denoise, deinterlace, tape restoration and standard upscaling run on any Windows PC; AI upscaling uses an NVIDIA RTX GPU).
- The app sends usage statistics (which tools ran, which MCP client connected, trial state) and crash reports to
  ContentaSoft, tagged with a hashed machine ID. They never contain your files; a crash report can contain a file
  name, but folder paths are removed. To turn them off, open the app and
  go to Settings, Privacy: Send usage statistics and crash reports. The same switch covers the command line and the
  MCP server. On a PC where nobody opens the app, set `"AllowTelemetry": false` in `%APPDATA%\AIVideoEnhancerStudio\settings.json`.
- Privacy policy, with the full list of what is sent: https://www.contenta-software.com/aivideoenhancer/privacy.php

## What runs

- As a Claude plugin it runs `server/launch.cmd` from the plugin folder, which looks for `aivideoenhancer.exe` in the app's
  install folder (`%LOCALAPPDATA%\Programs\AIVideoEnhancerStudio`), on your `PATH` or in `Program Files`, and runs
  `aivideoenhancer serve`. Nothing is downloaded. If the app is missing, the bundled Node launcher (`server/index.js`, the same
  bytes as the npm package `@contentasoft/ai-video-enhancer-mcp`, MIT, no dependencies; source: https://github.com/contentasoftware/mcp-launcher)
  or, without Node.js, the Windows PowerShell stub `server/stub.ps1` serves one tool, `get_started`. Neither sends
  anything over the network.
- While Claude Code uses the skill, it can use the plugin's MCP tools and run the app's own command-line tool in Bash or
  PowerShell without asking (`allowed-tools: Bash(aivideoenhancer *) PowerShell(aivideoenhancer *) Bash(aivideoenhancer.exe *) PowerShell(aivideoenhancer.exe *) mcp__plugin_contentasoft-ai-video-enhancer_ai-video-enhancer`). That permission ends when you send your next message.
  Other commands follow your own Claude Code permission settings.

## License

This plugin and the launcher are MIT-licensed (see LICENSE). AI Video Enhancer Studio itself is commercial software by
ContentaSoft AB.
