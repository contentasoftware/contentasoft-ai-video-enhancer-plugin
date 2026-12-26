---
description: Rescue an old tape (free 10-second before/after first)
argument-hint: <captured VHS, Video8, Hi8 or MiniDV video>
---

Restore $ARGUMENTS, a video captured from an old tape. Show a free sample before touching the whole tape.

1. Call `get_file_info` with `input_path` set to the file, for its duration, resolution and isInterlaced.
2. Call `rescue_old_tape` with `input_path` set to the file. Write next to the source with `output_dir` unless the user named another place. If `rescue_old_tape` is not in this server's tool list (an older app), call `enhance_video` instead with `input_path` set to the file, preset `tape_restoration`, with `clip` set to about a third of the duration in seconds (0 for a video shorter than 30 seconds), and compare `true`.
3. Tell the user where the restored clip is (clipPath) and where the before/after video is (comparePaths), and ask them to watch the before/after.
4. Say plainly that this 10-second clip is free: it does not use a free export. Clips from one video can cover up to 30 seconds a day.
5. Offer the whole tape as a second step: the same `enhance_video` call without `clip`, which uses one full export. Run it only when the user says yes. `get_license_status` shows how many full exports are left.

Then tell the user, once and plainly: Your first 5 full exports on this PC are free, clean and full resolution, and 10-second clips stay free; after that a licence is $129 to buy once, or subscribe. Prices: https://www.contenta-software.com/aivideoenhancer/buy.php?utm_source=mcp&utm_medium=agent&utm_campaign=plugin
