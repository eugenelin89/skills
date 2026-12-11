---
name: baseball-music-video
description: Plan, create, or revise a cinematic baseball player introduction or music video programmatically from a song and still photos. Use for beat-synced baseball montages, walk-up films, player hype videos, Thunder Mode recuts, and short edits with opening and closing artwork.
---

# Baseball music video

Create a player introduction that tells a story through real baseball action. Keep a reproducible timeline so the next edit can change a shot without rebuilding the whole film.

## 1. Establish the brief

- Identify the player, jersey number, team, title, song, photo folders, and destination. Use supplied details first. Ask only for missing essentials. Keep an unknown stat or title off screen.
- For an explicit request to reuse Christopher's original Thunder Mode settings, load [the saved preset](references/thunder-mode.json). Expand `~` to the user's home and check each path. Use the request's overrides. For another player or song, start fresh and keep the original player's details, paths, and timing out of the new edit.
- Default to the full track and a landscape 1080p MP4. For a short version, select a complete musical phrase with a strong entrance and resolution. Count the posters and fades inside the requested duration. Place the music under the first poster unless the request specifies a separate opening.
- Work locally with installed tools. Ask before downloading or installing software. Preserve the source files and prior exports. Choose the next free versioned filename for a recut.

## 2. Inspect and plan

Resolve the script paths below from this skill's directory. Keep project files, private manifests and previews in a separate writable work area.

On macOS with Swift, run [the photo review tool](scripts/scout.swift) with a song, a **new** review folder under an existing parent, and one or more photo directories. Set the variables below to absolute paths. Omit the last argument for a single folder.

```sh
swift -suppress-warnings scripts/scout.swift "$SONG" "$REVIEW" "$PHOTOS_A" "$PHOTOS_B"
```

Read `manifest.json` and inspect the numbered contact sheets. The manifest records audio duration, image paths, oriented dimensions, capture dates when available, and unreadable items. A photo ID belongs to that manifest only. On other systems, use installed media tools to inspect the song and build equivalent thumbnail sheets. Check that the selected photos decode at full size before rendering.

- Group shots by game and action. Verify the intended player with the number, uniform, team, season, and adjacent frames. Exclude uncertain shots and previously rejected photos. Use a full-resolution view when the number is obscured. Do not assume every player in a folder is the subject.
- Sort bursts by action phase and capture time. Keep a pitcher's throwing hand consistent. Select a clean portrait, an opening pose, a distinct closing pose, and the best pitching, hitting, fielding, running, and team sequences available.
- Probe installed decoders, graphics tools, encoders, and writable output locations. Distinguish available tools from untested fallbacks. Report the concept, timing, estimated production time, chosen tools, any downloads, and constraints.
- **Pause before rendering** for the user's go-ahead unless the current request or conversation already authorizes production. Respect a plan-only request. On approval, continue from the inspected inputs without asking again.

## 3. Program the edit

1. Decode the actual audio, account for encoder delay, and map the waveform. Mark the first audible note, local downbeats, breaks, drops, and final tail. Check tempo drift across the song. Confirm that the preset's 2.38 s entrance and 33.20 s drop still match before using its anchors.
2. Build a cue sheet. Use the preset's `cues` as a section outline for that recording. Subdivide sections into individual shots and store source IDs, crop keyframes, transitions, graphic layers, and sound cues with them. For an excerpt, subtract the excerpt's start time from source cues and discard out-of-range cues. Reserve the requested poster holds first. For a 30-second teaser with three-second posters, use 0–3 s, 3–27 s and 27–30 s. Put any tail fade inside the last hold.
3. Convert times to exact video frames with [the cue compiler](scripts/cues.py). Supply the actual mixed audio duration in seconds. Save its JSON output to a new file in the project work area.

```sh
python3 scripts/cues.py "$PLAN" --duration "$SECONDS_OF_AUDIO" --fps 30
```

Use a JSON object with a `cues` array. Give each cue a `shot` description and exactly one of `seconds` or `bar`. Start at zero seconds. For musical timing, supply `anchors` in seconds at regular bar intervals. The first anchor is bar 0. Set `bars_per_anchor` to the spacing, normally 4. Use fractional bars to place individual accents. The compiler interpolates between adjacent anchors, preserves extra shot fields, and rejects overlapping cuts. Render each range from `start` inclusive to `stop` exclusive. The last frame covers any remaining audio fraction.

4. Write and run the rendering code with an available stack. Use an installed FFmpeg pipeline or a native compositor and working audio/video codecs. Test a short opening, action transition, and ending before committing to a full encode. If a codec fails, test an available alternative before requesting an install.

## 4. Direct the picture and sound

- Open with a custom number emblem and reveal the player's name, team, and song title on the first phrase. Use team colors, readable type, and a clean player cutout. Reserve an unobstructed area for lettering. Treat broadcast styling as inspiration and avoid invented affiliations, logos, or achievements.
- Match the windup, stride, release and follow-through across consecutive frames. Land contact, a catch, or a release on a strong accent. Save split screens, light sweeps and fast wipes for changes in the music. Let quieter moments show practice, teammates and the player's personality.
- Animate a deliberate camera move for each shot. Protect faces, jersey numbers, hands, bat tips, gloves, and the ball throughout the move. Fit tall photos into panels where a landscape crop loses the action. Preserve the real player and uniform.
- Keep the song prominent. Mix original low rumbles, rises, glove pops or bat cracks sparingly at specific cues. Check peak levels after encoding. Finish with a second composition echoing the opening, hold it long enough to read, and let image and audio resolve together.

## 5. Verify and deliver

- Default to 1920 × 1080 at 30 fps, H.264, 4:2:0, BT.709, stereo AAC at 48 kHz. Optimize the MP4 for fast start. Embed the opening poster as cover art where supported.
- Inspect the first and last seconds, key contact frames, beginning and end of every moving crop, fastest transitions, and both posters. Correct awkward crops or text collisions. Check loud passages, the closing fade and sync at the beginning, middle, and end.
- Decode the complete export and check for errors, unexpected blank frames, missing audio, clipping and timing drift. Compare the final streams to the intended duration within one video frame. With FFmpeg, use `ffmpeg -v error -xerror -i "$MOVIE" -map 0:V:0 -map 0:a:0 -f null -` to check decoding, excluding attached artwork. Verify the actual delivered copy opens.
- Return the file location, length, format, size, and any limitations or unverified checks. Retain the edit script and cue sheet for revisions. Keep raw media and private previews out of the skill folder.
