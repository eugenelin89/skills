# Baseball player music video

Use this prompt for a full-song baseball introduction made from still photos. See [Thunder Mode](examples/thunder-mode.md) for the original request and a completed set of inputs.

## Copy and customize

```text
Create a cinematic, broadcast-style music video programmatically from my song and photos. Make the player feel like the person everyone came to see.

Player = {{player_name}}
Jersey number = {{number}}
Team = {{team}}
Title = {{song_title}}
Music file = {{audio_path}}
Photo folders = {{photo_folders}}
Output MP4 = {{output_path}}

First, check that you can read the music and both the images and their metadata. Tell me the concept, estimated production time, tools you plan to use, and whether anything needs to be downloaded. Wait for my go-ahead before rendering. Use installed tools where possible. Ask before downloading or installing software.

Once approved, produce the complete video and deliver it to the output path. Keep the original files intact. If an export already exists, give the new cut a distinct filename.

Build the edit around the music
- Use the entire track. Map the opening, tempo changes, downbeats, breaks, and final accents. Choose cuts and transitions to match the phrasing.
- Review the photos as a set. Use the jersey number and the surrounding sequence to check that each featured shot belongs to the right player. Omit doubtful shots. Keep group photos in context.
- Find bursts that tell a complete action. Time the pitch release, bat contact, or catch to a strong accent. Include pitching, batting, fielding, and running when the source photos support them.
- Give quieter passages room for practice, team moments, or details. Build toward the strongest sequence for the final chorus.

Give the film a visual identity
- Design original opening artwork with the number, player name, team, and song title. Animate the reveal into the first musical phrase.
- Use team colors, bold readable type, layered player cutouts, controlled camera moves, and a consistent cinematic grade. Save split screens, flashes, and light sweeps for key beats.
- Frame each shot individually. Check the full camera move for cropped faces, helmets, gloves, bats, and the ball. Preserve the player's appearance and real uniform details. Use only verified stats and avoid implying network endorsement.
- Finish on distinct closing artwork that echoes the opening. Hold it long enough to read, then let the picture and sound resolve together.

Sound and delivery
- Keep the song prominent. Mix restrained, original effects such as a low rumble, a glove pop, or a bat crack at specific moments. Avoid clipping, distracting volume changes, and abrupt cuts.
- Export a 16:9 MP4 at 1920 × 1080, 30 fps, H.264 with stereo AAC at 48 kHz. Embed the opening artwork as the cover if supported.
- Inspect the first and last seconds, transitions, and several action sequences. Decode the full file to check for errors, verify the duration and audio sync, and confirm the delivered file opens. Report the finished path, duration, size, and any limitations.
```
