"""Catch duplicate top-level methods before Godot can stall on a broken script."""
import pathlib
import re
import sys
root = pathlib.Path(__file__).resolve().parents[1]
errors = []
for path in sorted((root / "src").rglob("*.gd")):
    methods = {}
    for number, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
        match = re.match(r"^(?:static\s+)?func\s+(\w+)\s*\(", line)
        if not match:
            continue
        name = match.group(1)
        if name in methods:
            errors.append(f"{path.relative_to(root)}:{number}: duplicate {name} (first at {methods[name]})")
        methods[name] = number
if errors:
    print("\n".join(errors), file=sys.stderr)
    sys.exit(1)
print("Top-level GDScript method uniqueness: PASS")
