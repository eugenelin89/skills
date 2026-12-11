# Install and use individual skills

For **both skills in one plugin**, follow the [Eugene's Toolkit installation guide](../README.md#install-the-toolkit). The steps below cover standalone copies.

For a first try, [open the skill directly](#try-it-without-installing). For repeated use on your Mac, [link the skill to Codex](#install-in-codex-on-macos). For a separate ChatGPT installation, [use the Skills tab](#install-in-chatgpt).

| Skill | Folder name | What it does |
| --- | --- | --- |
| [MP3](mp3/SKILL.md) | `mp3` | Converts and verifies authorized audio, with optional Google Drive filing. Specify your account and music folder privately. |
| [Baseball Music Video](baseball-music-video/SKILL.md) | `baseball-music-video` | Plans and produces a baseball player introduction from photos and a song. Includes a [Thunder Mode preset](baseball-music-video/references/thunder-mode.json) with 24 section cues. |

For future skills, replace `baseball-music-video` in the commands with the folder name under `skills/`. Review the instructions and scripts first. Keep the **whole folder** together so references and helper scripts remain available.

## Try it without installing

Open the repository folder in a local Codex session. On this Mac it is `~/dev/prompts`. Paste the following into **chat**. This check only needs the files in the repo.

```text
Read skills/baseball-music-video/SKILL.md and its Thunder Mode preset.
Tell me the player, jersey number, team and opening concept.
Use only the preset. Do not scan photos or render anything.
```

Expect Christopher Lin, #75, UBC Junior Thunder and a winged crest. For just the wording, open the [original prompt](../prompts/video/baseball-player-intro/examples/thunder-mode.md).

## Install in Codex on macOS

### 1. Locate the repository

**Already have `~/dev/prompts`?** Skip to step 2. On a new Mac, run this in **Terminal**. The GitHub name is `skills` and the local folder is `prompts`.

```sh
mkdir -p "$HOME/dev"
git clone https://github.com/eugenelin89/skills.git "$HOME/dev/prompts"
```

### 2. Link one skill

Run this block in **Terminal**. Adjust `repo` if you keep the checkout elsewhere. The link makes the skill available across your local Codex projects and follows edits in this checkout. The command leaves any existing installation alone.

```sh
repo="$HOME/dev/prompts"
skill="baseball-music-video"
folder="$HOME/.agents/skills"
source_dir="$repo/skills/$skill"
target="$folder/$skill"

if [ ! -f "$source_dir/SKILL.md" ]; then
  printf 'Check the repository path and skill name. Missing %s\n' "$source_dir/SKILL.md"
elif [ -e "$target" ] || [ -L "$target" ]; then
  printf 'Already exists. Left unchanged: %s\n' "$target"
  ls -ld "$target"
else
  mkdir -p "$folder" && ln -s "$source_dir" "$target" && ls -ld "$target"
fi
```

For **one project only**, replace the `folder` line before running the block. For example, `folder="$HOME/dev/prompts/.agents/skills"` limits discovery to this repository. Choose one scope to avoid duplicates. Keep machine-specific links out of shared commits.

### 3. Verify and use it

Open a new Codex session. In the CLI or IDE, type `$` and select **Baseball Music Video**, or use `/skills` to look for it. Paste the next request in **chat**, where `$` selects a skill.

```text
Use $baseball-music-video with the Thunder Mode preset. Plan a 30-second
teaser for Christopher. Start the music with the opening poster and hold
each poster for three seconds inside the 30 seconds. Fade the audio over
the final second. Show me the timing, tools and ETA before rendering.
```

Check for a three-second opener, 24 seconds of action and a three-second closer. When you approve the plan, reply in the same conversation.

```text
Proceed with that plan. Save a new MP4 on my Desktop, preserve earlier
versions and verify the finished file. Ask before installing software.
```

For a **different player**, give the skill the new details and paths.

```text
Use $baseball-music-video to plan a full-song intro for [player], #[number],
of [team]. Use [song title], the audio file [path], and photos in [folders].
Save the finished video to [output path]. Show me the plan first.
```

The repository contains instructions, timing data and helpers. Supply the actual song and photos on the machine doing the work. The built-in review helper uses Swift on macOS. The cue helper uses Python 3. Rendering also requires a working video encoder. Check the [saved paths](baseball-music-video/references/thunder-mode.json) if you move your media.

## Install in ChatGPT

This is separate from the Mac link. Use this option only if your workspace offers skill uploads.

1. Review the skill folder, including the player's name and local paths in the preset. Only upload content you want in that workspace.
2. In ChatGPT, open **Plugins → Skills → Add → Upload from your computer**. Select the complete skill in the format requested. If the picker asks for a ZIP, use the Terminal commands below to package just this skill from the latest local commit.
3. Wait for the scan and complete any installation prompt. Look under **Installed**. In a new Work conversation, ask for a 30-second Thunder Mode teaser plan using **Baseball Music Video**. If the skill appears in the `@` menu, you can select it there.

**Optional ZIP for upload** — Run this in Terminal if needed. It creates a new folder on your Desktop and prints the ZIP path. It includes the preset and scripts. Uncommitted changes, photos and music stay out of this archive.

```sh
skill="baseball-music-video"
archive_dir="$(mktemp -d "$HOME/Desktop/skill-upload.XXXXXX")" &&
  git -C "$HOME/dev/prompts" archive --format=zip --output="$archive_dir/$skill.zip" HEAD:skills "$skill" &&
  printf 'Upload this file: %s\n' "$archive_dir/$skill.zip"
```

For a chat without access to your Mac, provide the media separately or use the local Codex workflow. If the upload option is missing, check workspace permissions or use the direct method above.

## Update, troubleshoot or remove

- **Update a linked skill.** Review the changes and run `git -C "$HOME/dev/prompts" pull --ff-only` on a clean checkout. The link follows the updated files. Refresh an uploaded ChatGPT copy separately.
- **Skill missing.** In Terminal, run `ls -ld "$HOME/.agents/skills/baseball-music-video"` and `ls "$HOME/.agents/skills/baseball-music-video/SKILL.md"`. Check for a moved checkout or a second nested skill folder. Open a fresh session in the intended project.
- **Remove the local link.** Use the block below for the user-wide link created in step 2. Adjust the two paths if you chose a different checkout or scope. It leaves the source files and unrelated installations intact.

```sh
target="$HOME/.agents/skills/baseball-music-video"
expected="$HOME/dev/prompts/skills/baseball-music-video"
if [ -L "$target" ] && [ "$(readlink "$target")" = "$expected" ]; then
  unlink "$target"
else
  printf 'No matching link found. Nothing changed.\n'
fi
```

See OpenAI's [local skills documentation](https://learn.chatgpt.com/docs/build-skills) and [ChatGPT installation and workspace permissions](https://help.openai.com/en/articles/20001066-skills-in-chatgpt).

## Add a skill

Give each reusable workflow a folder named after the skill. Its entry point is `skills/<name>/SKILL.md`. The folder name and the `name` field should match.

1. Copy [the skill template](../templates/skill.md) into the new folder as `SKILL.md`.
2. Replace the sample name and description. Describe what the skill does and when to use it.
3. Write the steps, expected output, and checks. Add `scripts/` for runnable helpers, `references/` for supporting instructions, or `assets/` for reusable resources only when needed.
4. Test with a representative request. Check that the result meets the stated criteria, then add a link to the [collection](../README.md).

To include a new standalone skill in Eugene's Toolkit, [update and rebuild the bundle](../README.md#maintain-the-collection).
