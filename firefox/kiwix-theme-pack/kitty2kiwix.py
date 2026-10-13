#!/usr/bin/env python3
"""Turn kitty terminal themes (.conf) into Kiwix theme styles for Stylus.

Usage:
    python3 kitty2kiwix.py OUTPUT_DIR theme1.conf theme2.conf ...

Writes one kiwix-theme-<name>.css per theme into OUTPUT_DIR, plus
stylus-import.json, which Stylus can import in one go (Manage -> Import).
Every theme only sets the colour variables; the "Kiwix Base" style does the
actual repainting, so Base must stay switched on.
"""
import json
import re
import sys
from pathlib import Path

URL_PREFIX = "http://localhost:8080"


def read_kitty_theme(path):
    """Return {key: '#rrggbb'} for every colour line in a kitty .conf file."""
    colours = {}
    for line in Path(path).read_text(errors="ignore").splitlines():
        m = re.match(r"^\s*(\w+)\s+(#[0-9a-fA-F]{6})\b", line)
        if m:
            colours[m.group(1)] = m.group(2).lower()
    return colours


def rgb(hex_colour):
    return [int(hex_colour[i:i + 2], 16) / 255 for i in (1, 3, 5)]


def luminance(hex_colour):
    """WCAG relative luminance (0 = black, 1 = white)."""
    def lin(c):
        return c / 12.92 if c <= 0.03928 else ((c + 0.055) / 1.055) ** 2.4
    r, g, b = (lin(c) for c in rgb(hex_colour))
    return 0.2126 * r + 0.7152 * g + 0.0722 * b


def contrast(a, b):
    """WCAG contrast ratio between two colours (1 to 21). 4.5+ is readable."""
    la, lb = sorted((luminance(a), luminance(b)), reverse=True)
    return (la + 0.05) / (lb + 0.05)


def mix(a, b, amount):
    """Blend colour a towards colour b by amount (0..1)."""
    ca, cb = rgb(a), rgb(b)
    out = [round((x + (y - x) * amount) * 255) for x, y in zip(ca, cb)]
    return "#{:02x}{:02x}{:02x}".format(*out)


def pick(colours, keys, bg, minimum=4.5):
    """First candidate colour that is readable on bg, else the most readable."""
    found = [colours[k] for k in keys if k in colours]
    for c in found:
        if contrast(c, bg) >= minimum:
            return c
    return max(found, key=lambda c: contrast(c, bg))


def readable(colour, bg, minimum=4.5):
    """Nudge a colour towards black or white, keeping its hue, until it is
    readable on bg. Colours that are already readable come back unchanged."""
    target = "#000000" if luminance(bg) > 0.4 else "#ffffff"
    step = 0.0
    out = colour
    while contrast(out, bg) < minimum and step < 1.0:
        step += 0.05
        out = mix(colour, target, step)
    return out


def build_palette(colours):
    bg = colours["background"]
    light = luminance(bg) > 0.4
    fg = readable(pick(colours, ["foreground", "color15", "color7"], bg), bg, 7)
    # Dark themes: try the bright variants first. Light themes: the normal ones.
    order = (lambda n, b: [n, b]) if light else (lambda n, b: [b, n])
    palette = {
        "--tn-bg": bg,
        "--tn-bg-alt": mix(bg, fg, 0.08),
        "--tn-fg": fg,
        "--tn-muted": mix(fg, bg, 0.3),
        "--tn-border": mix(bg, fg, 0.25),
        "--tn-blue": pick(colours, order("color4", "color12") + order("color6", "color14"), bg),
        "--tn-purple": pick(colours, order("color5", "color13") + ["foreground"], bg),
        "--tn-cyan": pick(colours, order("color3", "color11") + order("color6", "color14"), bg),
        "--tn-green": pick(colours, order("color2", "color10"), bg),
    }
    # Make sure every text colour is readable on this background.
    for key in ("--tn-blue", "--tn-purple", "--tn-cyan", "--tn-green", "--tn-muted"):
        palette[key] = readable(palette[key], bg)
    return light, palette


def theme_css(name, colours):
    light, palette = build_palette(colours)
    lines = [
        f"/* Kiwix theme: {name} (generated from kitty's {name} theme)",
        "   Needs the \"Kiwix Base\" style switched on too.",
        f"   Stylus: Applies to -> URLs starting with -> {URL_PREFIX} */",
        "html:root {",
    ]
    lines += [f"  {k}: {v};" for k, v in palette.items()]
    lines.append("}")
    if light:
        lines += [
            "",
            "/* Light theme: keep maths formulas dark (undo the base's inversion). */",
            "html:root body img.mwe-math-fallback-image-inline,",
            "html:root body img.mwe-math-fallback-image-display,",
            "html:root body .mwe-math-element img {",
            "  filter: none !important;",
            "}",
        ]
    sel_bg = colours.get("selection_background")
    sel_fg = colours.get("selection_foreground")
    if sel_bg and sel_fg:
        lines += ["", f"::selection {{ background: {sel_bg}; color: {sel_fg}; }}"]
    return "\n".join(lines) + "\n"


def main():
    if len(sys.argv) < 3:
        sys.exit(__doc__)
    out_dir = Path(sys.argv[1])
    out_dir.mkdir(parents=True, exist_ok=True)
    styles = []
    for conf in sys.argv[2:]:
        name = Path(conf).stem.replace("_", " ")
        colours = read_kitty_theme(conf)
        if "background" not in colours:
            print(f"skipped {conf}: no background colour")
            continue
        css = theme_css(name, colours)
        slug = re.sub(r"[^a-z0-9]+", "-", name.lower()).strip("-")
        (out_dir / f"kiwix-theme-{slug}.css").write_text(css)
        styles.append({
            "name": f"Theme: {name}",
            "enabled": False,
            "sections": [{"code": css, "urlPrefixes": [URL_PREFIX]}],
        })
        print(f"wrote kiwix-theme-{slug}.css")
    (out_dir / "stylus-import.json").write_text(json.dumps(styles, indent=2))
    print(f"wrote stylus-import.json with {len(styles)} themes")


if __name__ == "__main__":
    main()
