#!/usr/bin/env python3
"""Builds highlighting/textmate_data.blood from tm-grammars, tm-themes, and Blood's TextMate grammar.

Usage:
    python3 scripts/update-textmate.py
    python3 scripts/update-textmate.py --from-zip path/to/textmate.zip --blood-grammar path/to/blood.tmLanguage.json --blood-license path/to/LICENSE

Pins the same tm-grammars and tm-themes versions as Douze (matching Shiki), plus the official
TextMate grammar (`editors/textmate/blood.tmLanguage.json`) from anomalyco/blood.
"""

import argparse
import base64
import hashlib
import io
import json
import os
import re
import tarfile
import urllib.request
import zipfile

TM_GRAMMARS_VERSION = "1.32.22"
TM_GRAMMARS_SHA512 = "sha512-VKWL+UiqlGqbGHonRbrBc0kkqDIHUUiVO/A2rBTBz5LBXKA8Fe2f34O1YiBI7ED37tTUlT3MGmLf9+0F/H4/Ww=="

TM_THEMES_VERSION = "1.12.12"
TM_THEMES_SHA512 = "sha512-okyxQlASpDOtUA40+ZT0IGQyfObGOknntHY3kujfUlD8lj3ERMObDJNRgvlc/baVMsnJVQmtAB2nE7LFGTo0qQ=="

BLOOD_GRAMMAR_URL = "https://raw.githubusercontent.com/anomalyco/blood/dev/editors/textmate/blood.tmLanguage.json"
BLOOD_LICENSE_URL = "https://raw.githubusercontent.com/anomalyco/blood/dev/editors/textmate/LICENSE"

CHUNK_SIZE = 8192


def fetch_bytes(url: str) -> bytes:
    req = urllib.request.Request(url, headers={"User-Agent": "bouze-update-textmate"})
    with urllib.request.urlopen(req, timeout=60) as resp:
        return resp.read()


def parse_js_array_literal(index_js: str, export_name: str):
    marker = f"export const {export_name} = "
    start = index_js.index(marker) + len(marker)
    i = index_js.index("[", start)
    depth = 0
    in_str = None
    esc = False
    j = i
    while j < len(index_js):
        ch = index_js[j]
        if in_str:
            if esc:
                esc = False
            elif ch == "\\":
                esc = True
            elif ch == in_str:
                in_str = None
        else:
            if ch in ("'", '"'):
                in_str = ch
            elif ch == "[":
                depth += 1
            elif ch == "]":
                depth -= 1
                if depth == 0:
                    j += 1
                    break
        j += 1
    raw = index_js[i:j]
    # Convert JS object literal to JSON: single quotes -> double quotes, unquoted keys -> quoted keys, trailing commas removed.
    out = []
    k = 0
    n = len(raw)
    while k < n:
        ch = raw[k]
        if ch == "'":
            out.append('"')
            k += 1
            while k < n:
                c = raw[k]
                if c == "\\":
                    k += 1
                    if k < n:
                        nxt = raw[k]
                        if nxt == "'":
                            out.append("'")
                        else:
                            out.append("\\" + nxt)
                elif c == '"':
                    out.append('\\"')
                elif c == "'":
                    out.append('"')
                    k += 1
                    break
                else:
                    out.append(c)
                k += 1
        elif ch == '"':
            out.append(ch)
            k += 1
            while k < n:
                c = raw[k]
                out.append(c)
                if c == "\\" and k + 1 < n:
                    k += 1
                    out.append(raw[k])
                elif c == '"':
                    k += 1
                    break
                k += 1
        else:
            out.append(ch)
            k += 1
    s = "".join(out)
    s = re.sub(r"([{,\n\s])([A-Za-z_][A-Za-z0-9_]*)\s*:", r'\1"\2":', s)
    s = re.sub(r",\s*([\]}])", r"\1", s)
    return json.loads(s)


def load_from_npm() -> tuple[dict[str, bytes], dict]:
    entries: dict[str, bytes] = {}
    manifest: dict = {}
    pkgs = [
        ("tm-grammars", TM_GRAMMARS_VERSION, TM_GRAMMARS_SHA512),
        ("tm-themes", TM_THEMES_VERSION, TM_THEMES_SHA512),
    ]
    for name, version, expected in pkgs:
        url = f"https://registry.npmjs.org/{name}/-/{name}-{version}.tgz"
        data = fetch_bytes(url)
        actual = "sha512-" + base64.b64encode(hashlib.sha512(data).digest()).decode("ascii")
        if actual != expected:
            raise RuntimeError(f"{name}@{version}: integrity {actual} != expected {expected}")
        files: dict[str, bytes] = {}
        with tarfile.open(fileobj=io.BytesIO(data), mode="r:gz") as tf:
            for m in tf.getmembers():
                if m.isfile() and m.name.startswith("package/"):
                    f = tf.extractfile(m)
                    if f is not None:
                        files[m.name[len("package/"):]] = f.read()
        folder = "grammars" if name == "tm-grammars" else "themes"
        for path, content in files.items():
            if path.startswith(folder + "/") and path.endswith(".json"):
                compact = json.dumps(json.loads(content), separators=(",", ":")).encode("utf-8")
                entries[path] = compact
            elif path in ("LICENSE", "NOTICE"):
                entries[f"{name}/{path}"] = content
        index_js = files["index.js"].decode("utf-8")
        lists = {}
        for list_name in (["grammars", "injections"] if name == "tm-grammars" else ["themes"]):
            lists[list_name] = parse_js_array_literal(index_js, list_name)
        manifest[name] = {"version": version, "lists": lists}
    return entries, manifest


def build_zip_bytes(entries: dict[str, bytes]) -> bytes:
    buf = io.BytesIO()
    with zipfile.ZipFile(buf, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=9) as zout:
        for name in sorted(entries.keys()):
            info = zipfile.ZipInfo(name, date_time=(2026, 1, 1, 0, 0, 0))
            info.compress_type = zipfile.ZIP_DEFLATED
            zout.writestr(info, entries[name], compress_type=zipfile.ZIP_DEFLATED, compresslevel=9)
    return buf.getvalue()


def write_blood_file(out_path: str, zip_bytes: bytes):
    b64 = base64.b64encode(zip_bytes).decode("ascii")
    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    with open(out_path, "w", encoding="utf-8", newline="\n") as f:
        f.write("// Generated by scripts/update-textmate.py — do not edit by hand.\n")
        f.write("// Bundles tm-grammars, tm-themes, and anomalyco/blood's TextMate grammar (source.blood).\n")
        f.write("namespace bouze\n\n")
        f.write("pub fn asset_textmate_zip() -> Vec<u8> {\n")
        f.write(f"    let b = std.bytes.Bytes.with_capacity({len(b64)})\n")
        for i in range(0, len(b64), CHUNK_SIZE):
            chunk = b64[i:i + CHUNK_SIZE]
            f.write(f'    b.push_str("{chunk}")\n')
        f.write("    try { std.enc.base64_decode_vec(b.view_of(), std.enc.Base64.Standard)? } catch { _ => [] }\n")
        f.write("}\n")


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--from-zip", help="Existing Douze textmate.zip to reuse instead of fetching npm tarballs")
    parser.add_argument("--blood-grammar", help="Local path to blood.tmLanguage.json")
    parser.add_argument("--blood-license", help="Local path to Blood editors/textmate/LICENSE")
    parser.add_argument("--output", default=os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "highlighting", "textmate_data.blood"))
    args = parser.parse_args()

    if args.from_zip:
        entries = {}
        with zipfile.ZipFile(args.from_zip, "r") as zin:
            for name in zin.namelist():
                entries[name] = zin.read(name)
        manifest = json.loads(entries["manifest.json"])
    else:
        entries, manifest = load_from_npm()

    if args.blood_grammar:
        with open(args.blood_grammar, "rb") as f:
            blood_raw = f.read()
    else:
        blood_raw = fetch_bytes(BLOOD_GRAMMAR_URL)

    if args.blood_license:
        with open(args.blood_license, "rb") as f:
            blood_license = f.read()
    else:
        blood_license = fetch_bytes(BLOOD_LICENSE_URL)

    entries["grammars/blood.json"] = json.dumps(json.loads(blood_raw), separators=(",", ":")).encode("utf-8")
    entries["blood/LICENSE"] = blood_license

    grammars = manifest["tm-grammars"]["lists"]["grammars"]
    if not any(g.get("name") == "blood" for g in grammars):
        grammars.append({
            "name": "blood",
            "scopeName": "source.blood",
            "displayName": "Blood",
            "aliases": ["blood-lang"],
        })
        grammars.sort(key=lambda g: g["name"])

    entries["manifest.json"] = json.dumps(manifest, separators=(",", ":")).encode("utf-8")
    zip_bytes = build_zip_bytes(entries)
    write_blood_file(args.output, zip_bytes)
    print(f"Wrote {args.output} ({len(zip_bytes)} zip bytes, {len(entries)} entries)")


if __name__ == "__main__":
    main()
