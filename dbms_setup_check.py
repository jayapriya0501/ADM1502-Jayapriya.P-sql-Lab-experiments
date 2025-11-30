"""Utility script to verify MySQL and PostgreSQL CLIs on Windows.
Run with: uv run dbms_setup_check.py
"""
from __future__ import annotations

import shutil
import subprocess
from dataclasses import dataclass
from typing import List


@dataclass
class ToolStatus:
    name: str
    executable: str
    is_available: bool
    version_output: str | None
    install_hint: str


def check_tool(name: str, executable: str, version_args: List[str], install_hint: str) -> ToolStatus:
    path = shutil.which(executable)
    if not path:
        return ToolStatus(name, executable, False, None, install_hint)

    try:
        proc = subprocess.run(
            [executable, *version_args],
            capture_output=True,
            text=True,
            check=True,
        )
        version_text = proc.stdout.strip() or proc.stderr.strip() or "(version output empty)"
    except subprocess.CalledProcessError as exc:
        version_text = f"failed to run version command: {exc}"

    return ToolStatus(name, executable, True, version_text, install_hint)


def main() -> None:
    statuses = [
        check_tool(
            name="MySQL client",
            executable="mysql",
            version_args=["--version"],
            install_hint="Download installer: https://dev.mysql.com/downloads/installer/",
        ),
        check_tool(
            name="PostgreSQL client (psql)",
            executable="psql",
            version_args=["--version"],
            install_hint="Download installer: https://www.postgresql.org/download/windows/",
        ),
    ]

    for status in statuses:
        print(f"=== {status.name} ===")
        if status.is_available:
            print(f"Found executable '{status.executable}'.")
            print(f"Version info: {status.version_output}\n")
        else:
            print(f"Not found on PATH. Install via: {status.install_hint}\n")

    missing = [s.name for s in statuses if not s.is_available]
    if missing:
        print("Missing components:", ", ".join(missing))
    else:
        print("All requested database clients are installed and accessible.")


if __name__ == "__main__":
    main()
