# Skills

Give each reusable workflow a folder named after the skill. Its entry point is `skills/<name>/SKILL.md`. The folder name and the `name` field should match.

1. Copy [the skill template](../templates/skill.md) into the new folder as `SKILL.md`.
2. Replace the sample name and description. Describe what the skill does and when to use it.
3. Write the steps, expected output, and checks. Add `scripts/` for runnable helpers, `references/` for supporting instructions, or `assets/` for reusable resources only when needed.
4. Test with a representative request. Check that the result meets the stated criteria, then add a link to the [collection](../README.md).

Saving a skill here keeps it under version control. Installation or discovery depends on the assistant you use.
