---
description: Show me what is in this video
argument-hint: <video file>
---

Show the user what $ARGUMENTS is, without enhancing it.

1. Call `get_file_info` with `input_path` set to the file.
2. Answer in a few lines: its resolution, its duration, its frame rate, and whether it is interlaced (isInterlaced).
3. Say which preset fits: `tape_restoration` when the height is 576 lines or fewer or isInterlaced is true (an old tape, DV or TV capture). Otherwise call `list_presets` and name the one that fits what the user wants to fix.

This does not enhance or convert anything, so it does not use a free export.
If the user then wants an enhanced copy, tell them, once and plainly: Your first 5 full exports on this PC are free, clean and full resolution, and 10-second clips stay free; after that a licence is $129 to buy once, or subscribe. Prices: https://www.contenta-software.com/aivideoenhancer/buy.php?utm_source=mcp&utm_medium=agent&utm_campaign=plugin
