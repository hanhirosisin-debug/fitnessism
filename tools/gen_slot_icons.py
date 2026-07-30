"""Generate circular verb-slot icons for the opening desk."""
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1] / "assets" / "slots"
ROOT.mkdir(parents=True, exist_ok=True)


def save(img: Image.Image, name: str) -> None:
	path = ROOT / f"{name}.png"
	img.save(path)
	print("wrote", path)


def slot(bg, draw_fn) -> Image.Image:
	size = 256
	img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
	d = ImageDraw.Draw(img)
	d.ellipse([6, 6, 250, 250], fill=bg + (255,), outline=(120, 170, 185, 255), width=7)
	d.ellipse([22, 22, 234, 234], outline=(40, 55, 65, 180), width=3)
	draw_fn(d)
	return img


def work(d: ImageDraw.ImageDraw) -> None:
	d.rounded_rectangle([72, 108, 184, 172], radius=12, fill=(150, 160, 175, 255), outline=(235, 240, 245, 255), width=3)
	d.rectangle([108, 86, 148, 112], fill=(120, 130, 145, 255), outline=(235, 240, 245, 255), width=2)


def survival(d: ImageDraw.ImageDraw) -> None:
	d.ellipse([78, 92, 128, 142], fill=(210, 70, 85, 255))
	d.ellipse([118, 92, 168, 142], fill=(210, 70, 85, 255))
	d.polygon([(78, 120), (168, 120), (123, 188)], fill=(210, 70, 85, 255))
	d.arc([52, 52, 204, 204], start=210, end=330, fill=(140, 210, 230, 255), width=6)


def growth(d: ImageDraw.ImageDraw) -> None:
	d.rectangle([118, 150, 138, 205], fill=(95, 140, 75, 255))
	d.ellipse([88, 88, 142, 152], fill=(95, 185, 95, 255))
	d.ellipse([118, 68, 176, 132], fill=(75, 165, 85, 255))
	d.ellipse([70, 196, 186, 224], fill=(125, 95, 55, 255))


def give(d: ImageDraw.ImageDraw) -> None:
	d.ellipse([70, 110, 120, 160], fill=(220, 150, 90, 255), outline=(255, 220, 170, 255), width=3)
	d.ellipse([136, 110, 186, 160], fill=(90, 170, 190, 255), outline=(180, 230, 245, 255), width=3)
	d.line([(120, 135), (136, 135)], fill=(230, 220, 180, 255), width=6)
	d.polygon([(118, 128), (118, 142), (108, 135)], fill=(230, 220, 180, 255))
	d.polygon([(138, 128), (138, 142), (148, 135)], fill=(230, 220, 180, 255))


def reproduce(d: ImageDraw.ImageDraw) -> None:
	d.ellipse([86, 78, 170, 162], outline=(230, 180, 110, 255), width=7)
	d.ellipse([112, 104, 144, 136], fill=(230, 180, 110, 255))
	d.ellipse([96, 168, 124, 196], fill=(120, 190, 170, 255))
	d.ellipse([132, 168, 160, 196], fill=(120, 190, 170, 255))
	d.line([(128, 160), (110, 172)], fill=(180, 200, 160, 255), width=4)
	d.line([(128, 160), (146, 172)], fill=(180, 200, 160, 255), width=4)


def research(d: ImageDraw.ImageDraw) -> None:
	pts = [(128, 70), (178, 110), (168, 170), (88, 170), (78, 110)]
	for i, a in enumerate(pts):
		b = pts[(i + 1) % len(pts)]
		d.line([a, b], fill=(120, 210, 200, 255), width=4)
	for x, y in pts:
		d.ellipse([x - 10, y - 10, x + 10, y + 10], fill=(40, 70, 80, 255), outline=(160, 235, 220, 255), width=3)
	d.ellipse([118, 118, 138, 138], fill=(230, 210, 120, 255))


def recruit(d: ImageDraw.ImageDraw) -> None:
	d.ellipse([98, 78, 158, 138], fill=(170, 150, 130, 255), outline=(235, 220, 190, 255), width=3)
	d.polygon([(88, 190), (168, 190), (158, 140), (98, 140)], fill=(120, 110, 100, 255), outline=(235, 220, 190, 255))
	d.arc([64, 64, 192, 192], start=300, end=60, fill=(120, 200, 180, 255), width=5)


def main() -> None:
	save(slot((22, 26, 32), work), "work")
	save(slot((32, 20, 16), survival), "survival")
	save(slot((16, 28, 20), growth), "growth")
	save(slot((28, 22, 16), give), "give")
	save(slot((30, 24, 14), reproduce), "reproduce")
	save(slot((16, 26, 30), research), "research")
	save(slot((24, 24, 22), recruit), "outsider")
	print("done")


if __name__ == "__main__":
	main()
