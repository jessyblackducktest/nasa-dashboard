import os

from flask import request, send_file

# EXAMPLE ONLY - intentionally vulnerable, added by the Stage 2 demo PR.
# Vulnerability: Path Traversal (CWE-22): a request parameter is joined into a
# file path, so ?name=../../app.py reads files outside THUMB_DIR.

THUMB_DIR = "static/thumbnails"


def thumbnail():
    name = request.args.get("name", "")
    return send_file(os.path.join(THUMB_DIR, name))
