"""Install the same DUO skill for Claude Code and Codex."""

import sys
from pathlib import Path
from shutil import which


def install(source, destinations):
    for destination in destinations:
        if destination.exists() and destination.read_bytes() != source:
            sys.exit(f"Existing version kept at {destination}. Compare it before updating.")

    for destination in destinations:
        destination.parent.mkdir(parents=True, exist_ok=True)
        try:
            installed_file = destination.open("xb")
        except FileExistsError:
            if destination.read_bytes() != source:
                sys.exit(f"Existing version kept at {destination}. Compare it before updating.")
            print(f"Already installed: {destination}")
        else:
            try:
                with installed_file:
                    installed_file.write(source)
            except OSError:
                destination.unlink()
                raise
            print(f"Installed: {destination}")


def main():
    source = Path(__file__).with_name("SKILL.md").read_bytes()
    destinations = [
        Path.home() / folder / "skills" / "duo" / "SKILL.md"
        for folder in (".claude", ".agents")
    ]
    install(source, destinations)

    for command in ("claude", "codex", "hcom"):
        if not which(command):
            print(f"Missing from PATH: {command}")


if __name__ == "__main__":
    try:
        main()
    except OSError as error:
        sys.exit(f"DUO installation could not finish: {error}")
