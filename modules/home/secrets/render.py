"""Render Home Manager templates using the local rbw vault."""

import json
import subprocess
import sys
import tempfile
from functools import cache
from pathlib import Path

from jinja2 import Environment, StrictUndefined


@cache
def rbw(item, field):
    value = subprocess.check_output(
        ["rbw", "get", "--field", field, item], text=True, timeout=15
    ).rstrip("\n")
    if not value.strip() or len(value.splitlines()) != 1:
        raise ValueError("Expected a non-empty, single-line field")
    return value


def update(path, template):
    text = env.from_string(Path(template).read_text()).render(rbw=rbw)
    path.parent.mkdir(mode=0o700, parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=path.parent) as directory:
        tmp = Path(directory) / "rendered"
        tmp.touch(mode=0o600)
        tmp.write_text(text)
        tmp.replace(path)


if "--activation" in sys.argv and subprocess.run(["rbw", "unlocked"], timeout=5).returncode:
    sys.exit("rbw is locked or unavailable.")

env = Environment(undefined=StrictUndefined, keep_trailing_newline=True)
failed = False
for target, template in json.loads(Path(sys.argv[1]).read_text()).items():
    try:
        update(Path.home() / target, template)
    except Exception as error:
        print(f"{target} unchanged ({type(error).__name__})", file=sys.stderr)
        failed = True
sys.exit(failed)
