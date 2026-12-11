# Skills

## Available workflows

[Baseball Music Video](baseball-music-video/SKILL.md) plans and produces a player introduction using a song and photos. The [Thunder Mode preset](baseball-music-video/references/thunder-mode.json) includes the 24 main cues from Christopher's edit. The [original prompt and settings](../prompts/video/baseball-player-intro/examples/thunder-mode.md) are preserved separately.

If your assistant has the skill installed, try this request.

```text
Use $baseball-music-video to plan a new cut of Thunder Mode with the saved
settings. Lead with #75, sync the release to the bass entrance, and finish
on the over-the-shoulder portrait. Show me the plan before rendering.
```

With just this checkout, point the assistant to `skills/baseball-music-video/SKILL.md` from the repository root. The bundled Swift helper creates local review sheets on macOS. The Python 3 helper converts musical cues into frame ranges. The assistant still needs a working video encoder to render a movie.

## Add a skill

Give each reusable workflow a folder named after the skill. Its entry point is `skills/<name>/SKILL.md`. The folder name and the `name` field should match.

1. Copy [the skill template](../templates/skill.md) into the new folder as `SKILL.md`.
2. Replace the sample name and description. Describe what the skill does and when to use it.
3. Write the steps, expected output, and checks. Add `scripts/` for runnable helpers, `references/` for supporting instructions, or `assets/` for reusable resources only when needed.
4. Test with a representative request. Check that the result meets the stated criteria, then add a link to the [collection](../README.md).

Saving a skill here keeps it under version control. Installation or discovery depends on the assistant you use.
