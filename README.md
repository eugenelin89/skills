# Prompts and skills

**[Install and use a skill on your Mac or in ChatGPT](skills/README.md)** · [Try a skill without installing](skills/README.md#try-it-without-installing)

Start with a **prompt** for a request you want to repeat. Use a **skill** when the job needs a repeatable procedure, reference material, or scripts.

## Collection

| Prompt | Skill | Example | What it does |
| --- | --- | --- | --- |
| [Baseball player music video](prompts/video/baseball-player-intro/PROMPT.md) | [Baseball Music Video](skills/baseball-music-video/SKILL.md) | [Thunder Mode · #75](prompts/video/baseball-player-intro/examples/thunder-mode.md) | Turns photos and a song into a beat-synced player introduction with custom opening and closing artwork. |

[Skills directory](skills/README.md) · [Prompt template](templates/prompt.md) · [Skill template](templates/skill.md)

## Use the video skill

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

## Add to the collection

1. **Prompt** — Copy [the prompt template](templates/prompt.md) to `prompts/<category>/<name>/PROMPT.md`. Use short lowercase names with hyphens. Save a successful run in the adjacent `examples/` folder.
2. **Skill** — Follow the [skill guide](skills/README.md) and create `skills/<name>/SKILL.md`. Keep any supporting files with that skill.
3. **Index** — Link the new entry here with a short description so you can find it again. Git keeps the version history.

Keep source media, renders, credentials, and private notes outside Git. The root `local/` directory is ignored for that purpose. Review examples for names and local paths before sharing the repository.
