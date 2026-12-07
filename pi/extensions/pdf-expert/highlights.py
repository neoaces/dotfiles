# /// script
# dependencies = ["pymupdf"]
# ///
# Print markup annotations of a PDF as JSON, newest first: page, type, covered text, comment, color.
import json
import sys

import pymupdf  # pyright: ignore[reportMissingImports]  # installed by `uv run --script`

KINDS = {"Highlight", "Underline", "StrikeOut", "Squiggly", "Text", "FreeText"}
out = []
for page in pymupdf.open(sys.argv[1]):
    for a in page.annots() or []:
        kind = a.type[1]
        if kind not in KINDS:
            continue
        text = ""
        if a.vertices:  # text-markup quads: 4 points per line
            v = a.vertices
            text = " ".join(page.get_textbox(pymupdf.Quad(v[i:i + 4]).rect).strip() for i in range(0, len(v), 4))
        out.append({"page": page.number + 1, "type": kind, "text": " ".join(text.split()),
                    "comment": a.info.get("content", ""), "color": a.colors.get("stroke"),
                    "modified": a.info.get("modDate") or a.info.get("creationDate") or None})
# PDF dates (D:YYYYMMDD...) sort as strings; undated keep file order (later = newer).
out = [o for _, o in sorted(enumerate(out), key=lambda p: (p[1]["modified"] or "", p[0]), reverse=True)]
print(json.dumps(out))
