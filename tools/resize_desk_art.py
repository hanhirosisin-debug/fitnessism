from pathlib import Path
from PIL import Image

root = Path(__file__).resolve().parents[1] / "assets"
for p in (root / "cards").glob("*.png"):
	im = Image.open(p).convert("RGBA")
	im.thumbnail((512, 700), Image.Resampling.LANCZOS)
	im.save(p, optimize=True)
	print(p.name, im.size, p.stat().st_size)
desk = root / "desk" / "desk_surface.png"
im = Image.open(desk).convert("RGBA")
im = im.resize((1920, 1080), Image.Resampling.LANCZOS)
im.save(desk, optimize=True)
print("desk", im.size, desk.stat().st_size)
