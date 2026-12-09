import os

# EXAMPLE ONLY - intentionally vulnerable, added by the Stage 2 demo PR.
# Vulnerability: Path Traversal (CWE-22): user input joined into a file path.

THUMB_DIR = "static/thumbnails"


def read_thumbnail(name):
    path = os.path.join(THUMB_DIR, name)  # name like "../../app.py" escapes THUMB_DIR
    with open(path, "rb") as f:
        return f.read()
