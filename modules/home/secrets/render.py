"""Render Home Manager templates using the local rbw vault."""

import json
import os
import subprocess
import sys
import tempfile
from functools import cache
from pathlib import Path

from jinja2 import Environment, StrictUndefined


@cache
def rbw(item, field, user=None):
    args = ["rbw", "get", "--field", field, item]
    if user is not None:
        args.append(user)
    value = subprocess.check_output(args, text=True, timeout=15).rstrip("\n")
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


def setup_rbw():
    config = subprocess.run(["rbw", "config", "show"], capture_output=True)
    if config.returncode == 0 and json.loads(config.stdout).get("email"):
        return
    if not sys.stdin.isatty():
        sys.exit("Run sync-secrets in a terminal to configure rbw.")

    domain = input("Vaultwarden domain: ").strip().removeprefix("https://").rstrip("/")
    email = input("Vaultwarden email: ").strip()
    if not domain or "/" in domain or not email:
        sys.exit("Enter a Vaultwarden domain and email.")

    # Set pinentry first to avoid the agent pidfile race.
    # Keep email last for retries.
    os.umask(0o077)
    for key, value in [
        ("pinentry", "rbw-pinentry"),
        ("base_url", f"https://{domain}"),
        ("email", email),
    ]:
        if subprocess.run(["rbw", "config", "set", key, value]).returncode:
            sys.exit(f"Failed to set rbw {key}.")


try:
    if "--activation" in sys.argv:
        if subprocess.run(["rbw", "unlocked"], timeout=5).returncode:
            sys.exit("Run sync-secrets to initialize or unlock rbw.")
    else:
        setup_rbw()
        if subprocess.run(["rbw", "unlock"]).returncode:
            sys.exit("Failed to unlock rbw.")
except (EOFError, KeyboardInterrupt):
    sys.exit("Setup cancelled.")
except (OSError, ValueError, subprocess.TimeoutExpired) as error:
    sys.exit(f"Cannot prepare rbw ({type(error).__name__}).")

env = Environment(undefined=StrictUndefined, keep_trailing_newline=True)
failed = False
for target, template in json.loads(Path(sys.argv[1]).read_text()).items():
    try:
        update(Path.home() / target, template)
    except Exception as error:
        print(f"{target} unchanged ({type(error).__name__})", file=sys.stderr)
        failed = True
sys.exit(failed)
