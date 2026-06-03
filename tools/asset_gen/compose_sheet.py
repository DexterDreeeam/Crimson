"""
Compose multiple individual frame PNGs into a single horizontal sprite
sheet (and write the matching .source.md). Useful when an animation
generator outputs frame_0.png, frame_1.png, ... instead of a packed
sheet.

Owner: engineering-programmer.

Usage:
    python tools/asset_gen/compose_sheet.py \\
        --char vermillion --action walk \\
        --frames frame_0.png frame_1.png frame_2.png frame_3.png \\
        --fps 10 --tool PixelLab.ai --model v3-animation \\
        --prompt "vermillion chibi monk, walk cycle, 4 frames"
"""

from __future__ import annotations

import argparse
import datetime as _dt
import pathlib
import sys

from PIL import Image


REPO_ROOT = pathlib.Path(__file__).resolve().parents[2]
ASSETS_ROOT = REPO_ROOT / "game" / "assets" / "characters"


def _load_and_validate(paths: list[pathlib.Path]) -> list[Image.Image]:
    if not paths:
        sys.exit("[compose_sheet] need at least one --frames path")
    imgs: list[Image.Image] = []
    size: tuple[int, int] | None = None
    for p in paths:
        if not p.exists():
            sys.exit(f"[compose_sheet] frame not found: {p}")
        img = Image.open(p)
        if img.format != "PNG":
            sys.exit(f"[compose_sheet] {p}: expected PNG, got {img.format}")
        if img.mode != "RGBA":
            img = img.convert("RGBA")
        if size is None:
            size = img.size
        elif img.size != size:
            sys.exit(f"[compose_sheet] {p}: size {img.size} differs from first frame {size}")
        imgs.append(img)
    return imgs


def main() -> int:
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--char", required=True)
    p.add_argument("--action", required=True)
    p.add_argument("--frames", nargs="+", required=True, type=pathlib.Path)
    p.add_argument("--fps", type=int, default=8)
    p.add_argument("--tool", default="unknown")
    p.add_argument("--model", default="N/A")
    p.add_argument("--prompt", default="(none)")
    p.add_argument("--notes", default="")
    p.add_argument("--force", action="store_true")
    args = p.parse_args()

    imgs = _load_and_validate(args.frames)
    w, h = imgs[0].size
    sheet = Image.new("RGBA", (w * len(imgs), h), (0, 0, 0, 0))
    for i, img in enumerate(imgs):
        sheet.paste(img, (i * w, 0))

    out_dir = ASSETS_ROOT / args.char / args.action
    out_dir.mkdir(parents=True, exist_ok=True)
    target = out_dir / "sheet.png"
    if target.exists() and not args.force:
        sys.exit(f"[compose_sheet] {target} already exists; pass --force to overwrite.")
    sheet.save(target, "PNG")

    today = _dt.date.today().isoformat()
    md = (
        f"# {target.name} - source\n\n"
        f"- character:    {args.char}\n"
        f"- action:       {args.action}\n"
        f"- prompt:       {args.prompt!r}\n"
        f"- tool:         {args.tool}\n"
        f"- model:        {args.model}\n"
        f"- date:         {today}\n"
        f"- frame_count:  {len(imgs)}\n"
        f"- frame_size_px: {w}x{h}\n"
        f"- fps:          {args.fps}\n"
        f"- notes:        {args.notes or 'Composed via tools/asset_gen/compose_sheet.py'}\n"
    )
    target.with_suffix(".png.source.md").write_text(md, encoding="utf-8")
    print(f"[compose_sheet] wrote {target}  ({len(imgs)} x {w}x{h})")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
