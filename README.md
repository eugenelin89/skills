# Eugene's Toolkit

[Install the toolkit](#install-the-toolkit) · [Use one skill](skills/README.md) · [Browse prompts](#reuse-a-prompt)

One plugin bundles two skills. Use them together or choose either one for a single task.

| Skill | What you can ask for |
| --- | --- |
| [MP3](skills/mp3/SKILL.md) | Convert a recording to a tagged 320 kbps MP3, check the file, and optionally save it to Google Drive by artist and album. |
| [Baseball Music Video](skills/baseball-music-video/SKILL.md) | Turn photos and a song into a player intro. Includes the [Thunder Mode preset](skills/baseball-music-video/references/thunder-mode.json), a macOS photo review tool and a Python cue compiler. |

## Install the toolkit

### Codex CLI

Use a current Codex CLI with the `plugin` command. In Terminal, run these commands once.

```sh
codex plugin marketplace add eugenelin89/skills --ref main
codex plugin add eugenes-toolkit@eugenelin89
codex plugin list --marketplace eugenelin89
```

Look for `eugenes-toolkit@eugenelin89` in the installed list. Open a new session and type `$` to select a skill. If you also have a standalone copy, look for the toolkit prefix. Try either prompt without accessing your files.

```text
Use $eugenes-toolkit:mp3 to show the Drive path you would use for the
song Night Game by Demo Band on the album Spring. Don't create anything.
```

Expect `music/Demo Band/Spring/Spring_Night Game.mp3`.

```text
Use $eugenes-toolkit:baseball-music-video to plan a 30-second Thunder Mode
teaser with two three-second posters and a one-second audio fade at the end.
Use the preset only. Don't open my photos or render.
```

Expect 0–3 seconds for the opening, 3–27 for action and 27–30 for the closing poster. The fade runs from 29 to 30 seconds.

### ChatGPT

A GitHub checkout or CLI install does not add an entry to the ChatGPT web picker. If your workspace supports plugin imports, use one of these routes.

- **GitHub import** — In the [Admin Console](https://admin.openai.com/), open **Plugins → Add → Import marketplace**. Use `https://github.com/eugenelin89/skills` for Source, leave Path empty and use `main` for Branch. Review the result and enable access for the intended users.
- **Upload plugin** — If your workspace offers this option, use the [plugin-only ZIP instructions](#make-a-plugin-zip) below. The repository's **Download ZIP** includes the entire collection.

Once the plugin is available, install **Eugene's Toolkit** in **Plugins**. In a new Chat or Work conversation, type `@` and select **Eugene's Toolkit** under **Plugins**. Try “Convert this attached recording to a tagged MP3 and return it here.” You can also ask for both steps in one request.

> Make a 320 kbps MP3 from my recording and use it to plan a 30-second intro from these baseball photos. Show me the timing before rendering.

If your account has no plugin import option, try the [standalone instructions](skills/README.md#install-in-chatgpt) where available or use the CLI. See OpenAI's [plugin packaging](https://developers.openai.com/plugins/build/plugins), [GitHub import](https://help.openai.com/en/articles/20001504-importing-and-syncing-plugin-marketplaces-from-github) and [upload guide](https://help.openai.com/en/articles/20001256-plugins-in-chatgpt).

### Files and permissions

Supply your own media and use recordings you have permission to convert. The plugin includes instructions and helpers. Conversion and rendering require a host with suitable media tools such as FFmpeg and ffprobe. The photo reviewer uses Swift on macOS. The cue compiler uses Python 3. Cloud sessions need access to the files you provide. The example Mac paths only work on a machine with those files.

For Drive filing, connect Google Drive and specify the intended account and music folder privately. The public MP3 skill contains no account or folder ID. Installation grants no Drive access. The [Thunder Mode example](prompts/video/baseball-player-intro/examples/thunder-mode.md) uses the existing player preset only when requested.

### Make a plugin ZIP

From a checkout of this repository, run the following in Terminal. It exports just the [plugin folder](plugins/eugenes-toolkit) from the current commit to a new temporary directory. The two manifests and `skills/` sit at the archive root.

```sh
out="$(mktemp -d)" &&
  git archive --format=zip --output="$out/eugenes-toolkit.zip" HEAD:plugins/eugenes-toolkit &&
  printf '%s\n' "$out/eugenes-toolkit.zip"
```

## Prompts and examples

[Baseball player intro prompt](prompts/video/baseball-player-intro/PROMPT.md) · [Thunder Mode example](prompts/video/baseball-player-intro/examples/thunder-mode.md) · [Prompt template](templates/prompt.md) · [Skill template](templates/skill.md)

### Use the video skill from a checkout

From a chat with access to this repository, try the following request.

```text
Use skills/baseball-music-video/SKILL.md and the saved Thunder Mode preset.
Plan a 30-second teaser with music under both three-second posters.
Show me the timing, tools and ETA before rendering.
```

For another player, supply the name, number, team, song, photo folders and destination. The [skill guide](skills/README.md) also shows how to invoke an installed copy.

## Reuse a prompt

Open the prompt, fill in the inputs, and paste the request into a new chat. With a coding agent working in this repository, you can also refer to a file directly.

```text
Read prompts/video/baseball-player-intro/PROMPT.md and use the settings in
prompts/video/baseball-player-intro/examples/thunder-mode.md.
Check that the source files are available and give me the plan first.
```

## Maintain the collection

1. **Prompt** — Copy [the prompt template](templates/prompt.md) to `prompts/<category>/<name>/PROMPT.md`. Use short lowercase names with hyphens. Save a successful run in the adjacent `examples/` folder.
2. **Skill** — Follow the [skill guide](skills/README.md) and create `skills/<name>/SKILL.md`. Keep any supporting files with that skill.
3. **Bundle** — Edit the standalone sources under `skills/`. To include a new skill, add its name and extra files to `SKILLS` in [the build script](scripts/bundle_toolkit.py). Review each new file for private information. Update the version and listing in the [portable manifest](plugins/eugenes-toolkit/plugin.json).
4. **Check** — Run the commands below. Commit the sources and generated copies together. Edit the portable manifest only. The script generates the Codex compatibility manifest and checks the [marketplace entry](.agents/plugins/marketplace.json).

```sh
python3 scripts/bundle_toolkit.py
python3 scripts/bundle_toolkit.py --check
```

After a release, run `codex plugin marketplace upgrade eugenelin89` to refresh the Git marketplace and check the installed version with `codex plugin list --marketplace eugenelin89`. Manually uploaded copies need a new upload.

Keep source media, renders, credentials, and private notes outside Git. The root `local/` directory is ignored for that purpose. Review examples for names and local paths before sharing the repository.
