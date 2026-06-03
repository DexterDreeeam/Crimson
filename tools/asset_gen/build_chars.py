"""
Composable sprite builder for Crimson — initial idle sprites for
Vermillion and Iron Shade.

Each sprite is laid out as a multi-line string with one character per
pixel. The palette dict maps each character to an RGBA tuple. Run this
script to regenerate the PNG sprites and their .source.md siblings.

Owner: prop-designer (palettes + layouts) + engineering-programmer
       (script harness). Per .copilot/instructions.md §6 every
       generated asset gets a sibling .source.md recording prompt,
       tool, model version, and date.

Usage:
    python tools/asset_gen/build_chars.py [--out <path>]
"""

from __future__ import annotations

import argparse
import datetime as _dt
import pathlib
import sys

from PIL import Image


VERMILLION_PALETTE: dict[str, tuple[int, int, int, int]] = {
    ".": (0, 0, 0, 0),
    "o": (58, 10, 20, 255),
    "h": (40, 22, 18, 255),
    "H": (78, 42, 30, 255),
    "s": (243, 197, 163, 255),
    "S": (200, 150, 120, 255),
    "e": (26, 26, 26, 255),
    "R": (200, 16, 46, 255),
    "r": (138, 10, 31, 255),
    "B": (26, 26, 26, 255),
    "g": (74, 74, 74, 255),
    "G": (110, 110, 110, 255),
    "k": (16, 16, 16, 255),
}


IRONSHADE_PALETTE: dict[str, tuple[int, int, int, int]] = {
    ".": (0, 0, 0, 0),
    "o": (26, 26, 32, 255),
    "s": (217, 178, 148, 255),
    "S": (170, 130, 100, 255),
    "m": (10, 10, 10, 255),
    "I": (90, 96, 104, 255),
    "i": (46, 52, 56, 255),
    "L": (130, 138, 146, 255),
    "b": (138, 58, 58, 255),
    "B": (90, 30, 30, 255),
    "g": (74, 42, 22, 255),
    "G": (52, 28, 14, 255),
    "k": (16, 16, 16, 255),
}


VERMILLION_IDLE = [
    "........................",  # 00  width = 24
    "........................",  # 01
    "..........oooo..........",  # 02
    ".........oHHHHo.........",  # 03
    "........ohhhhhho........",  # 04
    "........ohhhhhho........",  # 05
    ".......ohhhhhhhho.......",  # 06
    ".......osssssssso.......",  # 07
    "......osssssssssso......",  # 08
    "......oseeo..oeeso......",  # 09
    "......osssssssssso......",  # 10
    ".......osssSSssso.......",  # 11
    "........osssssso........",  # 12
    "..........oBo...........",  # 13
    ".......orrRRRRrro.......",  # 14
    "......orRRRRRRRRro......",  # 15
    "......oRRRRRRRRRRo......",  # 16
    "......oRRRBBBBRRRo......",  # 17
    "......oRRRBBBBRRRo......",  # 18
    "......oRRRRRRRRRRo......",  # 19
    "......oRRRRRRRRRRo......",  # 20
    "......orRRRRRRRRro......",  # 21
    ".......orrRRRRrro.......",  # 22
    "........oRRrrRRo........",  # 23
    ".......ogg....ggo.......",  # 24
    ".......ogg....ggo.......",  # 25
    ".......ogg....ggo.......",  # 26
    ".......ogg....ggo.......",  # 27
    "......ogggg..ggggo......",  # 28
    "......okkkk..kkkko......",  # 29
    ".......ooo....ooo.......",  # 30
    "........................",  # 31
]


IRONSHADE_IDLE = [
    "............................",  # 00  width = 28
    "............................",  # 01
    "............................",  # 02
    "...........oooooo...........",  # 03
    "..........obbbbbbo..........",  # 04
    "..........obbbBBbo..........",  # 05
    ".........obbbbbbbbo.........",  # 06
    "........ossssssssso.........",  # 07
    "........ommmmmmmmmo.........",  # 08
    "........omm.mm.mmmo.........",  # 09
    "........ommmmmmmmmo.........",  # 10
    ".........ossssssso..........",  # 11
    ".........osssSSsso..........",  # 12
    "..........osssssso..........",  # 13
    "...........oIIIo............",  # 14
    "......oIIIIIIIIIIIIIIIo.....",  # 15
    "......oIILIIIIIIIIIILIo.....",  # 16
    "......oIIIIIIIIIIIIIIIo.....",  # 17
    "......oIIIIIIIIIIIIIIIo.....",  # 18
    "......oIIIiiiiiiiIIIIIo.....",  # 19
    "......oIIIIIIIIIIIIIIIo.....",  # 20
    "......oIIIIIIIIIIIIIIIo.....",  # 21
    "......oIIIIgggggIIIIIIo.....",  # 22
    "......oIIIggggggIIIIIIo.....",  # 23
    "......oiIIIIIIIIIIIIIio.....",  # 24
    ".......oIIIIIIIIIIIIIo......",  # 25
    ".......oiIIIIIIIIIIIIio.....",  # 26
    "........oggggoggggo.........",  # 27
    "........ogggg.ggggo.........",  # 28
    "........ogggg.ggggo.........",  # 29
    "........okkkk.kkkko.........",  # 30
    "........okkkk.kkkko.........",  # 31
    "........okkkk.kkkko.........",  # 32
    "........okkkk.kkkko.........",  # 33
    ".......okkkkk.kkkkko........",  # 34
    ".......okkkkk.kkkkko........",  # 35
    "........oooo...oooo.........",  # 36
    "............................",  # 37
    "............................",  # 38
    "............................",  # 39
]


def _validate(rows: list[str], width: int, height: int, name: str) -> None:
    if len(rows) != height:
        sys.exit(f"[build_chars] {name}: expected {height} rows, got {len(rows)}")
    for i, row in enumerate(rows):
        if len(row) != width:
            sys.exit(f"[build_chars] {name}: row {i} has {len(row)} cols, expected {width}: {row!r}")


def build_sprite(rows: list[str], palette: dict[str, tuple[int, int, int, int]],
                 width: int, height: int, name: str) -> Image.Image:
    _validate(rows, width, height, name)
    img = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    pixels = img.load()
    for y, row in enumerate(rows):
        for x, ch in enumerate(row):
            if ch not in palette:
                sys.exit(f"[build_chars] {name}: unknown palette char {ch!r} at ({x},{y})")
            pixels[x, y] = palette[ch]
    return img


def write_source_md(target_png: pathlib.Path, *, character: str, frame_count: int,
                    frame_size: tuple[int, int], fps: int, action: str) -> None:
    today = _dt.date.today().isoformat()
    md = (
        f"# {target_png.name} - source\n\n"
        f"- character:    {character}\n"
        f"- action:       {action}\n"
        f"- prompt:       (no AI prompt - composable sprite builder)\n"
        f"- tool:         tools/asset_gen/build_chars.py\n"
        f"- model:        N/A (deterministic Python + Pillow)\n"
        f"- date:         {today}\n"
        f"- frame_count:  {frame_count}\n"
        f"- frame_size_px: {frame_size[0]}x{frame_size[1]}\n"
        f"- fps:          {fps}\n"
        f"- notes:        Initial chibi-pixel idle frame, 16-bit-ish palette\n"
        f"                with same-colour-darker outlines. Regenerate by\n"
        f"                running the build script.\n"
    )
    target_png.with_suffix(".png.source.md").write_text(md, encoding="utf-8")


def main() -> int:
    parser = argparse.ArgumentParser(description="Generate Crimson character sprites.")
    parser.add_argument(
        "--out",
        type=pathlib.Path,
        default=pathlib.Path(__file__).resolve().parents[2] / "game" / "assets" / "characters",
        help="Root directory under which game/assets/characters/<id>/idle/sheet.png is written.",
    )
    args = parser.parse_args()
    out_root: pathlib.Path = args.out

    targets = [
        ("vermillion", VERMILLION_IDLE, VERMILLION_PALETTE, 24, 32),
        ("iron_shade", IRONSHADE_IDLE, IRONSHADE_PALETTE, 28, 40),
    ]
    for char_id, rows, palette, width, height in targets:
        img = build_sprite(rows, palette, width, height, char_id)
        idle_dir = out_root / char_id / "idle"
        idle_dir.mkdir(parents=True, exist_ok=True)
        target = idle_dir / "sheet.png"
        img.save(target, "PNG")
        write_source_md(
            target,
            character=char_id,
            frame_count=1,
            frame_size=(width, height),
            fps=4,
            action="idle",
        )
        print(f"[build_chars] wrote {target}  ({width}x{height})")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
