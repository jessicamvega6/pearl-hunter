#!/usr/bin/env python3
"""Generate the ten starting level files, src/levels/level_NN.tres.

Run once to create the files (or again to reset them). After that, tune the
.tres files by hand in the Godot editor: they are the source of truth, and
this script is only a starting point. It's deterministic, so the same run
always produces the same levels.

Usage:
  python3 tools/generate_levels.py            # write all ten
  python3 tools/generate_levels.py --check    # exit 1 if a file would change
"""

import random
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "src" / "levels"
SCREEN_H = 720.0

# From features/story_and_depth.feature and the level data mockup.
SKY = [0.5, 0.45, 0.405, 0.3645, 0.05, 0.0, 0.0, 0.0, 0.0, 0.0]
# The style A palette: bright turquoise near the surface down to near-black,
# eased so the shallow levels stay bright. Every channel falls each level, so
# each level is darker than the one before.
WATER_SHALLOW = ("3CCBE8", "1D86C8")
WATER_DEEP = ("0A2440", "030B16")


def _mix(a: str, b: str, t: float) -> str:
    return "".join(f"{round(int(a[i:i + 2], 16) * (1 - t) + int(b[i:i + 2], 16) * t):02X}" for i in (0, 2, 4))


WATER = [tuple(_mix(WATER_SHALLOW[k], WATER_DEEP[k], (n / 9) ** 0.85) for k in (0, 1)) for n in range(10)]
# From features/predators.feature, "Predators by level".
PREDATORS = [
    ["sea_bird"],
    ["sea_bird", "dolphin"],
    ["sea_bird", "dolphin", "seal"],
    ["sea_bird", "seal", "shark"],
    ["sea_bird", "shark"],
    ["shark", "killer_whale"],
    ["shark", "killer_whale"],
    ["shark", "killer_whale"],
    ["shark", "killer_whale"],
    ["shark", "killer_whale", "fishing_net"],
]


def color(hex_code: str) -> str:
    r, g, b = (int(hex_code[i:i + 2], 16) / 255 for i in (0, 2, 4))
    return f"Color({r:.4f}, {g:.4f}, {b:.4f}, 1)"


def vectors(points) -> str:
    flat = ", ".join(f"{x:g}, {y:g}" for x, y in points)
    return f"PackedVector2Array({flat})"


def build(n: int) -> str:
    rng = random.Random(1000 + n)
    sky = SKY[n - 1]
    top = SCREEN_H * sky + 50.0          # keep everything in the water
    bottom = SCREEN_H - 50.0
    length = 9000.0 + 800.0 * (n - 1)    # later levels are longer
    start, end = 1800.0, length - 1200.0

    # Pearls: groups of three along the level (level 10 has 10).
    pearl_count = 10 if n == 10 else 9
    groups = (pearl_count + 2) // 3
    pearls = []
    for g in range(groups):
        x = start + (end - start) * (g + 0.5) / groups
        y = rng.uniform(top + 40, bottom - 40)
        for i in range(min(3, pearl_count - len(pearls))):
            pearls.append((round(x + i * 70), round(y + (i - 1) * 28)))

    # Fish: evenly spaced, at random heights.
    fish_count = 10 + n
    fish = [(round(start * 0.6 + (end - start * 0.6) * (i + 0.5) / fish_count),
             round(rng.uniform(top, bottom))) for i in range(fish_count)]

    # Predators: more on deeper levels, spread along the level.
    spawns = []
    for kind in PREDATORS[n - 1]:
        if kind == "fishing_net":
            spawns += [(kind, round(length * f), 0) for f in (0.45, 0.75)]
            continue
        count = 2 + n // 2 if kind == "sea_bird" else 2 + n // 3
        for i in range(count):
            x = start + 600 + (end - start - 600) * (i + rng.uniform(0.2, 0.8)) / count
            # Flocks fly in the middle of the sky band (30-70% of the way down),
            # well clear of the top edge; in a thin strip of sky, in its middle.
            sky_px = SCREEN_H * sky
            low, high = (sky_px * 0.3, sky_px * 0.7) if sky_px >= 100 else (sky_px / 2, sky_px / 2)
            y = rng.uniform(low, high) if kind == "sea_bird" \
                else rng.uniform(top + 30, bottom - 30)
            spawns.append((kind, round(x), round(y)))
    spawns.sort(key=lambda s: s[1])

    kinds = ", ".join(f'"{k}"' for k, _, _ in spawns)
    return "\n".join([
        '[gd_resource type="Resource" script_class="LevelDefinition" load_steps=2 format=3]',
        "",
        '[ext_resource type="Script" path="res://src/levels/level_definition.gd" id="1_def"]',
        "",
        "[resource]",
        'script = ExtResource("1_def")',
        f"number = {n}",
        f"sky_share = {sky:g}",
        f"water_top = {color(WATER[n - 1][0])}",
        f"water_bottom = {color(WATER[n - 1][1])}",
        f"length = {length:g}",
        f"pearls = {vectors(pearls)}",
        f"fish = {vectors(fish)}",
        f"predator_kinds = PackedStringArray({kinds})",
        f"predator_positions = {vectors([(x, y) for _, x, y in spawns])}",
        "",
    ])


def main() -> int:
    check = "--check" in sys.argv[1:]
    changed = []
    for n in range(1, 11):
        path = OUT / f"level_{n:02d}.tres"
        text = build(n)
        if not path.exists() or path.read_text() != text:
            changed.append(path.name)
            if not check:
                path.write_text(text)
    if check and changed:
        print("Would change: " + ", ".join(changed))
        return 1
    print(("Up to date" if not changed else "Wrote " + ", ".join(changed)) if not check else "Up to date")
    return 0


if __name__ == "__main__":
    sys.exit(main())
