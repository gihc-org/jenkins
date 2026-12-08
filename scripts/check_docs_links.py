#!/usr/bin/env python3
"""Validate local links in Markdown sources and generated mdBook HTML."""

from __future__ import annotations

import html
import re
import sys
from pathlib import Path
from urllib.parse import unquote, urlsplit


REPO_ROOT = Path(__file__).resolve().parent.parent
DOCS_DIR = REPO_ROOT / "docs"
BOOK_DIR = REPO_ROOT / "book"

MARKDOWN_LINK = re.compile(r"\[[^\]]*\]\(([^)\s]+)(?:\s+[\"'][^\"']*[\"'])?\)")
HTML_HREF = re.compile(r'href="([^"]+)"')
HTML_ID = re.compile(r'\bid="([^"]+)"')

SKIP_SCHEMES = {
    "data",
    "javascript",
    "mailto",
    "tel",
}


def local_target(source: Path, raw_target: str) -> tuple[Path, str] | None:
    """Return the resolved local path and fragment, or None for external links."""
    target = html.unescape(raw_target.strip())
    if target.startswith("<") and target.endswith(">"):
        target = target[1:-1]

    parsed = urlsplit(target)
    if parsed.scheme.lower() in SKIP_SCHEMES or parsed.netloc:
        return None
    if parsed.scheme and not parsed.path:
        return None

    path = unquote(parsed.path)
    if not path:
        return source, unquote(parsed.fragment)

    resolved = (source.parent / path).resolve()
    return resolved, unquote(parsed.fragment)


def check_markdown_sources() -> int:
    checked = 0
    errors: list[str] = []

    for source in sorted(DOCS_DIR.rglob("*.md")):
        text = source.read_text(encoding="utf-8")
        for raw_target in MARKDOWN_LINK.findall(text):
            resolved = local_target(source, raw_target)
            if resolved is None:
                continue
            target, _fragment = resolved
            checked += 1
            if not target.exists():
                errors.append(
                    f"{source.relative_to(REPO_ROOT)}: missing source target "
                    f"{raw_target}"
                )

    if errors:
        print("Markdown source link errors:", file=sys.stderr)
        print("\n".join(f"- {error}" for error in errors), file=sys.stderr)
    else:
        print(f"Markdown source links: {checked} checked")
    return len(errors)


def check_generated_html() -> int:
    checked = 0
    errors: list[str] = []

    if not BOOK_DIR.is_dir():
        print(f"Missing generated book directory: {BOOK_DIR}", file=sys.stderr)
        return 1

    for source in sorted(BOOK_DIR.rglob("*.html")):
        if source.name in {"404.html", "print.html"}:
            continue
        text = source.read_text(encoding="utf-8", errors="replace")
        for raw_target in HTML_HREF.findall(text):
            resolved = local_target(source, raw_target)
            if resolved is None:
                continue
            target, fragment = resolved
            checked += 1

            if target.is_dir():
                target = target / "index.html"

            if not target.exists():
                errors.append(
                    f"{source.relative_to(REPO_ROOT)}: missing HTML target "
                    f"{raw_target}"
                )
                continue

            if fragment and target.suffix == ".html":
                target_text = target.read_text(encoding="utf-8", errors="replace")
                ids = {html.unescape(value) for value in HTML_ID.findall(target_text)}
                if fragment not in ids:
                    errors.append(
                        f"{source.relative_to(REPO_ROOT)}: missing anchor "
                        f"{raw_target}"
                    )

    if errors:
        print("Generated HTML link errors:", file=sys.stderr)
        print("\n".join(f"- {error}" for error in errors), file=sys.stderr)
    else:
        print(f"Generated HTML links: {checked} checked")
    return len(errors)


def main() -> int:
    markdown_errors = check_markdown_sources()
    html_errors = check_generated_html()
    return 1 if markdown_errors or html_errors else 0


if __name__ == "__main__":
    raise SystemExit(main())
