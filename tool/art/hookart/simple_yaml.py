"""A tiny YAML subset parser for art/configs/*.yaml.

Blender's bundled Python has no PyYAML, and the pipeline must not pip-install
into it. Configs therefore use a small subset of YAML:

* block mappings (``key: value``) nested by indentation (spaces only),
* block sequences of scalars or mappings (``- item``),
* flow sequences ``[a, b, c]`` and flow mappings ``{a: 1, b: 2}`` of scalars,
* scalars: int, float, true/false, null, plain or quoted strings,
* ``#`` comments.

Anything else raises ``ValueError`` with the line number.
"""

from __future__ import annotations

import re

_INT = re.compile(r"^[-+]?\d+$")
_FLOAT = re.compile(r"^[-+]?(\d+\.\d*|\.\d+|\d+)([eE][-+]?\d+)?$")


def _strip_comment(line: str) -> str:
    out, quote = [], None
    for i, ch in enumerate(line):
        if quote:
            if ch == quote:
                quote = None
        elif ch in "'\"":
            quote = ch
        elif ch == "#" and (i == 0 or line[i - 1] in " \t"):
            break
        out.append(ch)
    return "".join(out).rstrip()


def _split_flow(body: str) -> list[str]:
    parts, depth, cur, quote = [], 0, [], None
    for ch in body:
        if quote:
            cur.append(ch)
            if ch == quote:
                quote = None
            continue
        if ch in "'\"":
            quote = ch
        elif ch in "[{":
            depth += 1
        elif ch in "]}":
            depth -= 1
        elif ch == "," and depth == 0:
            parts.append("".join(cur).strip())
            cur = []
            continue
        cur.append(ch)
    tail = "".join(cur).strip()
    if tail:
        parts.append(tail)
    return parts


def scalar(text: str):
    t = text.strip()
    if t.startswith("[") and t.endswith("]"):
        return [scalar(p) for p in _split_flow(t[1:-1])]
    if t.startswith("{") and t.endswith("}"):
        out = {}
        for p in _split_flow(t[1:-1]):
            k, _, v = p.partition(":")
            out[k.strip()] = scalar(v)
        return out
    if len(t) >= 2 and t[0] == t[-1] and t[0] in "'\"":
        return t[1:-1]
    if t in ("", "~", "null"):
        return None
    if t == "true":
        return True
    if t == "false":
        return False
    if _INT.match(t):
        return int(t)
    if _FLOAT.match(t):
        return float(t)
    return t


def loads(text: str):
    lines = []
    for no, raw in enumerate(text.splitlines(), 1):
        if "\t" in raw[: len(raw) - len(raw.lstrip())]:
            raise ValueError(f"line {no}: tabs are not allowed for indentation")
        s = _strip_comment(raw)
        if s.strip():
            lines.append((no, len(s) - len(s.lstrip(" ")), s.strip()))
    value, pos = _block(lines, 0, 0 if not lines else lines[0][1])
    if pos != len(lines):
        raise ValueError(f"line {lines[pos][0]}: unexpected indentation")
    return value


def _block(lines, pos, indent):
    if pos >= len(lines):
        return None, pos
    if lines[pos][2].startswith("- ") or lines[pos][2] == "-":
        return _seq(lines, pos, indent)
    return _map(lines, pos, indent)


def _map(lines, pos, indent):
    out = {}
    while pos < len(lines) and lines[pos][1] == indent:
        no, _, text = lines[pos]
        key, sep, rest = text.partition(":")
        if not sep or text.startswith("- "):
            raise ValueError(f"line {no}: expected 'key: value'")
        key = key.strip()
        if key in out:
            raise ValueError(f"line {no}: duplicate key '{key}'")
        pos += 1
        if rest.strip():
            out[key] = scalar(rest)
        elif pos < len(lines) and lines[pos][1] > indent:
            out[key], pos = _block(lines, pos, lines[pos][1])
        else:
            out[key] = None
    return out, pos


def _seq(lines, pos, indent):
    out = []
    while pos < len(lines) and lines[pos][1] == indent and (
        lines[pos][2].startswith("- ") or lines[pos][2] == "-"
    ):
        no, _, text = lines[pos]
        item = text[1:].strip()
        if not item:
            pos += 1
            value, pos = _block(lines, pos, lines[pos][1]) if pos < len(lines) else (None, pos)
            out.append(value)
            continue
        if re.match(r"^[A-Za-z_][\w-]*\s*:(\s|$)", item):
            # Mapping item: re-read it as a mapping indented past the dash.
            child = indent + (len(text) - len(item))
            lines[pos] = (no, child, item)
            value, pos = _map(lines, pos, child)
            out.append(value)
        else:
            out.append(scalar(item))
            pos += 1
    return out, pos


def load(path: str):
    with open(path, encoding="utf-8") as f:
        return loads(f.read())
