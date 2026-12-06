#!/usr/bin/env python3
"""Cut the final art out of art/style_a.svg, one SVG per drawing, for Godot.

art/style_a.svg holds every approved drawing as reusable defs in its own
coordinates. For each drawing listed in ASSETS this writes a standalone
assets/art/<name>.svg that Godot's SVG importer can read: shared shapes
(<use>) are copied in place, colour variables (var(--x)) are filled in,
style="" is turned into plain attributes, and the net's repeating mesh
pattern becomes explicit lines. Each file is drawn at twice its in-game size
so it stays crisp on high-density phones.

It also writes scenes/art/art_sheet.gd: where each texture sits relative to
the node that draws it (its anchor) and its size in game pixels.

Usage: python3 tools/export_art.py
"""
import copy
import math
import re
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SOURCE = ROOT / "art" / "style_a.svg"
OUT = ROOT / "assets" / "art"
SHEET = ROOT / "scenes" / "art" / "art_sheet.gd"
SVG_NS = "http://www.w3.org/2000/svg"
DENSITY = 2.0  # texture pixels per game pixel

# name: source id, view box (x, y, w, h) in the drawing's coordinates,
# scale (drawing units -> game pixels), anchor (drawing point at the node's origin),
# and options: flip (mirror left-right), drop (paths to leave out, by their d prefix).
ASSETS = {
    "squid": dict(source="squid", box=(-54, 25, 288, 60), scale=0.55, anchor=(139.6, 55)),
    "shark": dict(source="shark", box=(-6, -80, 312, 196), scale=0.62, anchor=(140, 50)),
    "dolphin": dict(source="dolphin", box=(-6, -36, 316, 134), scale=0.63, anchor=(136, 44)),
    "seal": dict(source="seal", box=(-20, -4, 316, 104), scale=0.58, anchor=(125, 44)),
    "killer_whale": dict(source="orca", box=(-6, -102, 422, 232), scale=0.83, anchor=(180, 52)),
    "sea_bird": dict(source="gull", box=(-92, -90, 208, 112), scale=0.26, anchor=(0, -10)),
    "sea_bird_dive": dict(source="gullDive", box=(-92, -30, 216, 52), scale=0.34, anchor=(16, -6), flip=True),
    "pearl": dict(source="pearlS", box=(-32, -32, 64, 64), scale=14 / 19, anchor=(0, 0)),
    "pearl_big": dict(source="pearlS", box=(-32, -32, 64, 64), scale=36 / 19, anchor=(0, 0)),
    "fish": dict(source="fish", box=(-2, -8, 80, 52), scale=0.4, anchor=(37, 20)),
    "boat": dict(source="boat", box=(-216, -262, 432, 322), scale=1.5, anchor=(0, 0), drop=["M196 -130 L196 150"]),
    "net": dict(source="net", box=(96, 64, 408, 354), scale=1.0, anchor=(110, 80),
                drop=["M300 0 L130 80 M300 0 L470 80"]),
    "cave_mouth_sky": dict(source="caveMouthSky", box=(-80, -84, 160, 152), scale=1.2, anchor=(0, 0)),
    "cave_mouth_deep": dict(source="caveMouthDeep", box=(-80, -84, 160, 152), scale=1.2, anchor=(0, 0)),
    "lighthouse": dict(source="lighthouse", box=(622, -14, 94, 86), scale=1.1, anchor=(644, 68)),
    "cloud": dict(source="cloud", box=(-2, -14, 200, 118), scale=1.0, anchor=(98, 50)),
    "kelp": dict(source="kelp", box=(-34, -244, 124, 250), scale=0.6, anchor=(40, 0)),
    "ink_puff": dict(source="inkPuff", box=(-32, -32, 64, 64), scale=0.5, anchor=(0, 0)),
    "sparkle": dict(source="sparkle", box=(-13, -13, 26, 26), scale=0.5, anchor=(0, 0)),
    # The family on the You Win screen: bodies without arms, anchored where the
    # arms join the head, at full drawing size (FamilySquid scales them down).
    "squid_body": dict(source="squidBody", box=(26, 0, 300, 94), scale=1.0, anchor=(50, 44)),
    "mate_body": dict(source="mateBody", box=(26, 0, 300, 94), scale=1.0, anchor=(50, 44)),
    "baby_peach": dict(source="babyPeach", box=(26, -4, 214, 98), scale=1.0, anchor=(50, 44)),
    "baby_mint": dict(source="babyMint", box=(26, -4, 214, 98), scale=1.0, anchor=(50, 44)),
    "baby_rose": dict(source="babyRose", box=(26, -4, 214, 98), scale=1.0, anchor=(50, 44)),
    "baby_lilac": dict(source="babyLilac", box=(26, -4, 214, 98), scale=1.0, anchor=(50, 44)),
}

ET.register_namespace("", SVG_NS)
LINK = "{http://www.w3.org/1999/xlink}href"


def tag(el):
    return el.tag.split("}")[-1]


def load_library():
    root = ET.parse(SOURCE).getroot()
    return {el.get("id"): el for el in root.iter() if el.get("id")}


def parse_style(style):
    out = {}
    for part in (style or "").split(";"):
        if ":" in part:
            k, v = part.split(":", 1)
            out[k.strip()] = v.strip()
    return out


def resolve_vars(text, env):
    return re.sub(r"var\((--[\w-]+)\)", lambda m: env.get(m.group(1), "none"), text)


def expand(el, lib, env):
    """A deep copy of `el` with <use> replaced by its target and CSS variables filled in."""
    styles = parse_style(el.get("style"))
    env = {**env, **{k: v for k, v in styles.items() if k.startswith("--")}}
    name = tag(el)
    if name == "use":
        ref = (el.get("href") or el.get(LINK))[1:]
        out = ET.Element(f"{{{SVG_NS}}}g")
        for k, v in el.attrib.items():
            if k not in ("href", LINK, "x", "y"):
                out.set(k, v)
        target = expand(lib[ref], lib, env)
        target.attrib.pop("id", None)
        out.append(target)
    else:
        out = ET.Element(el.tag, dict(el.attrib))
        out.text = el.text
        for child in el:
            out.append(expand(child, lib, env))
    # style="" -> attributes, with variables resolved
    if out.get("style"):
        for k, v in parse_style(out.get("style")).items():
            if not k.startswith("--"):
                out.set(k, resolve_vars(v, env))
        del out.attrib["style"]
    for k, v in list(out.attrib.items()):
        if "var(" in v:
            out.set(k, resolve_vars(v, env))
    return out


def mesh_lines(x, y, w, h, spacing, stroke, width, offset=(0, 0)):
    """The net mesh pattern (a grid rotated 45 degrees) as plain lines."""
    g = ET.Element(f"{{{SVG_NS}}}g", {"stroke": stroke, "stroke-width": str(width), "fill": "none"})
    step = spacing * math.sqrt(2)  # lines `spacing` apart, measured along the x axis
    ox, oy = offset
    c = x - h
    while c < x + w + step:
        # One line each way, long enough to cross the whole box (the net clips them).
        ET.SubElement(g, f"{{{SVG_NS}}}path", {"d": f"M{c + ox:.1f} {y + h + oy:.1f} L{c + h + ox:.1f} {y + oy:.1f}"})
        ET.SubElement(g, f"{{{SVG_NS}}}path", {"d": f"M{c + ox:.1f} {y + oy:.1f} L{c + h + ox:.1f} {y + h + oy:.1f}"})
        c += step
    return g


def replace_patterns(el, lib):
    for parent in el.iter():
        for i, child in enumerate(list(parent)):
            fill = child.get("fill", "")
            m = re.match(r"url\(#(\w+)\)", fill)
            if m and tag(lib.get(m.group(1), ET.Element("x"))) == "pattern":
                pat = lib[m.group(1)]
                line = next(pat.iter(f"{{{SVG_NS}}}path"))
                shift = re.search(r"translate\(([-\d.]+) ([-\d.]+)\)", pat.get("patternTransform", ""))
                offset = (float(shift.group(1)), float(shift.group(2))) if shift else (0, 0)
                x, y, w, h = (float(child.get(a, 0)) for a in ("x", "y", "width", "height"))
                lines = mesh_lines(x, y, w, h, float(pat.get("width")), line.get("stroke"), line.get("stroke-width"), offset)
                if child.get("opacity"):
                    lines.set("opacity", child.get("opacity"))
                parent.remove(child)
                parent.insert(i, lines)


def drop_paths(el, prefixes):
    for parent in el.iter():
        for child in list(parent):
            if tag(child) == "path" and any(child.get("d", "").startswith(p) for p in prefixes):
                parent.remove(child)


def references(el):
    found = set()
    for e in el.iter():
        for v in e.attrib.values():
            found.update(re.findall(r"url\(#([\w-]+)\)", v))
    return found


def build(name, spec, lib):
    body = expand(lib[spec["source"]], lib, {})
    body.attrib.pop("id", None)
    replace_patterns(body, lib)
    drop_paths(body, spec.get("drop", []))
    x, y, w, h = spec["box"]
    ax, ay = spec["anchor"]
    s = spec["scale"]
    if spec.get("flip"):
        wrapper = ET.Element(f"{{{SVG_NS}}}g", {"transform": "scale(-1 1)"})
        wrapper.append(body)
        body = wrapper
        x, ax = -(x + w), -ax
    svg = ET.Element(f"{{{SVG_NS}}}svg", {
        "width": f"{w * s * DENSITY:.0f}", "height": f"{h * s * DENSITY:.0f}", "viewBox": f"{x} {y} {w} {h}"})
    defs = ET.SubElement(svg, f"{{{SVG_NS}}}defs")
    # Shared gradients and clips, in a fixed order so re-exporting is stable.
    pending, seen = sorted(references(body)), set()
    while pending:
        ref = pending.pop(0)
        if ref in seen or ref not in lib:
            continue
        seen.add(ref)
        d = expand(lib[ref], lib, {})
        defs.append(d)
        pending += sorted(references(d))
    svg.append(body)
    ET.indent(svg)
    (OUT / f"{name}.svg").write_text(ET.tostring(svg, encoding="unicode") + "\n")
    return (x - ax) * s, (y - ay) * s, w * s, h * s


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    SHEET.parent.mkdir(parents=True, exist_ok=True)
    lib = load_library()
    rows = []
    for name, spec in ASSETS.items():
        ox, oy, w, h = build(name, spec, lib)
        rows.append(f'\t"{name}": Rect2({ox:.2f}, {oy:.2f}, {w:.2f}, {h:.2f}),')
        print(f"{name:16s} {w:7.1f} x {h:6.1f} px")
    SHEET.write_text(
        "class_name ArtSheet\nextends RefCounted\n"
        "## Where each final-art texture sits, in game pixels, relative to the node\n"
        "## that draws it. Generated by tools/export_art.py from art/style_a.svg:\n"
        "## don't edit by hand.\n\n"
        "const RECTS := {\n" + "\n".join(rows) + "\n}\n")


if __name__ == "__main__":
    main()
