"""
Universal sprite importer — take a PNG produced by ANY external tool
(PixelLab.ai, Retro Diffusion, ComfyUI, Aseprite, etc.) and drop it
into the Crimson asset tree with the mandatory .source.md sibling.

Owner: engineering-programmer (harness). The actual art-direction
decisions belong to prop-designer / character-animator.

Usage:
    python tools/asset_gen/import_sprite.py \\
        --char vermillion --action idle \\
        --src ~/Downloads/vermillion_idle.png \\
        --tool PixelLab.ai --model "v3-character" \\
        --prompt "crimson monk, 24x32, chibi, vermillion robe, ..."

Required flags: --char, --action, --src
Optional: --tool, --model, --prompt, --fps, --notes
"""

from __future__ import annotations

import argparse
import datetime as _dt
import pathlib
import shutil
import sys

from PIL import Image


REPO_ROOT = pathlib.Path(__file__).resolve().parents[2]
ASSETS_ROOT = REPO_ROOT / "game" / "assets" / "characters"

VALID_ACTIONS = {"idle", "walk", "punch_left", "punch_right", "heal", "hurt", "death"}


def _validate_png(src: pathlib.Path) -> Image.Image:
    if not src.exists():
        sys.exit(f"[import_sprite] source PNG not found: {src}")
    try:
        img = Image.open(src)
    except Exception as exc:
        sys.exit(f"[import_sprite] cannot open {src}: {exc}")
    if img.format != "PNG":
        sys.exit(f"[import_sprite] expected PNG, got {img.format}")
    if img.mode != "RGBA":
        print(f"[import_sprite] converting {img.mode} -> RGBA")
        img = img.convert("RGBA")
    return img


def _write_source_md(target_png: pathlib.Path, *, character: str, action: str,
                     frame_count: int, frame_size: tuple[int, int], fps: int,
                     tool: str, model: str, prompt: str, notes: str) -> None:
    today = _dt.date.today().isoformat()
    md = (
        f"# {target_png.name} - source\n\n"
        f"- character:    {character}\n"
        f"- action:       {action}\n"
        f"- prompt:       {prompt!r}\n"
        f"- tool:         {tool}\n"
        f"- model:        {model}\n"
        f"- date:         {today}\n"
        f"- frame_count:  {frame_count}\n"
        f"- frame_size_px: {frame_size[0]}x{frame_size[1]}\n"
        f"- fps:          {fps}\n"
        f"- notes:        {notes}\n"
    )
    target_png.with_suffix(".png.source.md").write_text(md, encoding="utf-8")


def main() -> int:
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--char", required=True, help="Character id (folder name).")
    p.add_argument("--action", required=True,
                   help=f"Animation action. One of: {sorted(VALID_ACTIONS)}.")
    p.add_argument("--src", required=True, type=pathlib.Path,
                   help="Source PNG (full sprite sheet or single frame).")
    p.add_argument("--tool", default="unknown",
                   help="Generator tool name, e.g. 'PixelLab.ai', 'ComfyUI', 'Aseprite'.")
    p.add_argument("--model", default="N/A",
                   help="Model name + version, or N/A for manual art.")
    p.add_argument("--prompt", default="(none)",
                   help="The exact prompt or art-direction sentence used.")
    p.add_argument("--frame-count", type=int, default=1,
                   help="Number of frames packed in the sheet (default 1).")
    p.add_argument("--fps", type=int, default=4,
                   help="Intended playback fps for this animation (default 4).")
    p.add_argument("--notes", default="",
                   help="Free-form notes (cleanup steps, palette source, etc.).")
    p.add_argument("--force", action="store_true",
                   help="Overwrite existing sheet.png if present.")
    args = p.parse_args()

    if args.action not in VALID_ACTIONS:
        sys.exit(f"[import_sprite] invalid --action {args.action!r}; expected one of {sorted(VALID_ACTIONS)}")

    img = _validate_png(args.src)
    char_dir = ASSETS_ROOT / args.char
    if not char_dir.exists():
        sys.exit(f"[import_sprite] character dir does not exist (create it first or pick an existing one): {char_dir}")

    action_dir = char_dir / args.action
    action_dir.mkdir(parents=True, exist_ok=True)
    target = action_dir / "sheet.png"
    if target.exists() and not args.force:
        sys.exit(f"[import_sprite] {target} already exists; pass --force to overwrite.")
    img.save(target, "PNG")

    w, h = img.size
    frame_w = w // max(1, args.frame_count)
    _write_source_md(
        target,
        character=args.char,
        action=args.action,
        frame_count=args.frame_count,
        frame_size=(frame_w, h),
        fps=args.fps,
        tool=args.tool,
        model=args.model,
        prompt=args.prompt,
        notes=args.notes or "Imported via tools/asset_gen/import_sprite.py",
    )
    print(f"[import_sprite] wrote {target}  ({w}x{h}, {args.frame_count} frame(s))")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
