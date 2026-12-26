---
description: Steady a shaky video (free 10-second before/after first)
argument-hint: <video file>
---

Steady $ARGUMENTS. Show a free sample before touching the whole video.

1. Call `get_file_info` with `input_path` set to the file, for its duration and resolution.
2. Call `try_video_fix` with `input_path` set to the file and `problem` `shaky`. Write next to the source with `output_dir` unless the user named another place. If `try_video_fix` is not in this server's tool list (an older app), call `enhance_video` instead with `input_path` set to the file, stabilize `medium`, with `clip` set to about a third of the duration in seconds (0 for a video shorter than 30 seconds), and compare `true`.
3. Tell the user where the steadied clip is (clipPath) and where the before/after video is (comparePaths). Mention that steadying zooms in a little to hide the moving edge of the picture.
4. Say plainly that this 10-second clip is free: it does not use a free export.
5. Offer the whole video as a second step: the same `enhance_video` call without `clip`, which uses one full export. If the clip still shakes, offer stabilize `strong` instead. Run it only when the user says yes.

Then tell the user, once and plainly: Your first 5 full exports on this PC are free, clean and full resolution, and 10-second clips stay free; after that a licence is $129 to buy once, or subscribe. Prices: https://www.contenta-software.com/aivideoenhancer/buy.php?utm_source=mcp&utm_medium=agent&utm_campaign=plugin
