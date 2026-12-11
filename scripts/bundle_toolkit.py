"""Build or check the installable copy from an explicit list of public files."""

import argparse
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PLUGIN = ROOT / "plugins/eugenes-toolkit"
# Keep an allowlist so local media and private settings never get copied by a glob.
SKILLS = {
    "baseball-music-video": ("references/thunder-mode.json", "scripts/cues.py", "scripts/scout.swift"),
    "mp3": ("assets/icon.svg",),
}


def bundle():
    manifest = json.loads((PLUGIN / "plugin.json").read_text(encoding="utf-8"))
    catalog = json.loads((ROOT / ".agents/plugins/marketplace.json").read_text(encoding="utf-8"))
    entries = [p for p in catalog["plugins"] if p["name"] == manifest["name"]]
    if (len(entries) != 1 or manifest["name"] != PLUGIN.name or
            entries[0]["source"] != {"source": "local", "path": "./plugins/" + PLUGIN.name}):
        raise SystemExit("Check the marketplace entry and plugin name.")

    # Generate the older Codex format from the same identity and display settings.
    compat = {k: v for k, v in manifest.items() if k not in ("$schema", "extensions")}
    compat["skills"] = "./skills/"
    compat.update(manifest["extensions"]["com.openai"])
    files = {Path(".codex-plugin/plugin.json"): (json.dumps(compat, indent=2) + "\n").encode()}

    for name, extras in SKILLS.items():
        for item in ("SKILL.md", "agents/openai.yaml", *extras):
            path = Path("skills", name, item)
            src = ROOT / path
            if src.resolve() != src or not src.is_file():
                raise SystemExit(f"Expected a regular source file at {path}")
            files[path] = src.read_bytes()
        header = files[Path("skills", name, "SKILL.md")].decode().split("---", 2)
        if len(header) != 3 or header[0] or f"name: {name}" not in header[1].splitlines():
            raise SystemExit(f"Check the name in skills/{name}/SKILL.md")
    return files


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="check without writing")
    args = parser.parse_args()
    files = bundle()
    for path in PLUGIN.rglob("*"):
        rel = path.relative_to(PLUGIN)
        if path.is_symlink() or (path.is_file() and rel != Path("plugin.json") and rel not in files):
            raise SystemExit(f"Unexpected package entry. Review {rel} before distributing.")
    changed = []
    for rel, data in files.items():
        dest = PLUGIN / rel
        if dest.is_file() and dest.read_bytes() == data:
            continue
        changed.append(str(rel))
        if not args.check:
            dest.parent.mkdir(parents=True, exist_ok=True)
            dest.write_bytes(data)
    if args.check and changed:
        raise SystemExit("Run python3 scripts/bundle_toolkit.py to update " + ", ".join(changed))
    print(f"Toolkit ready with {len(SKILLS)} skills and {len(files) + 1} files.")


if __name__ == "__main__":
    main()
