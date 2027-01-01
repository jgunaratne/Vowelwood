#!/usr/bin/env python3
"""Draws the tile layer of AppIcon.icon. Needs Pillow and Liberation Sans Bold."""
import json
import pathlib

from PIL import Image, ImageDraw, ImageFont

ICON = pathlib.Path(__file__).parent.parent / "Vowelwood/App/AppIcon.icon"
FONT = "/usr/share/fonts/truetype/liberation/LiberationSans-Bold.ttf"
SCALE = 2


def layer(draw_on):
    image = Image.new("RGBA", (1024 * SCALE, 1024 * SCALE))
    draw_on(ImageDraw.Draw(image))
    return image.resize((1024, 1024), Image.LANCZOS)


def tile(d):
    d.rounded_rectangle([196 * SCALE, 196 * SCALE, 828 * SCALE, 828 * SCALE], 130 * SCALE, "#FBF6E9")


def letter(d):
    d.text((490 * SCALE, 506 * SCALE), "V", "#1B1713", ImageFont.truetype(FONT, 470 * SCALE), anchor="mm")
    d.text((722 * SCALE, 706 * SCALE), "4", "#1B1713", ImageFont.truetype(FONT, 130 * SCALE), anchor="mm")


def group(name, glass):
    return {
        "layers": [{"glass": glass, "image-name": f"{name}.png", "name": name}],
        "shadow": {"kind": "neutral", "opacity": 0.5 if glass else 0},
        "specular": glass,
        "translucency": {"enabled": False, "value": 0.1},
    }


if __name__ == "__main__":
    (ICON / "Assets").mkdir(parents=True, exist_ok=True)
    layer(tile).save(ICON / "Assets/tile.png")
    layer(letter).save(ICON / "Assets/letter.png")
    icon = {
        "fill": {
            "linear-gradient": ["srgb:0.20000,0.28000,0.35000,1.00000", "srgb:0.07500,0.12500,0.16500,1.00000"],
            "orientation": {"start": {"x": 0.5, "y": 0}, "stop": {"x": 0.5, "y": 1}},
        },
        "groups": [group("letter", False), group("tile", True)],
        "supported-platforms": {"squares": "shared"},
    }
    (ICON / "icon.json").write_text(json.dumps(icon, indent=2) + "\n")
