from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1] / "assets"
(ROOT / "cards").mkdir(parents=True, exist_ok=True)
(ROOT / "slots").mkdir(parents=True, exist_ok=True)


def save(img: Image.Image, path: Path) -> None:
	img.save(path)
	print("wrote", path, path.stat().st_size)


def card_base(bg=(18, 28, 34), size=512):
	img = Image.new("RGBA", (size, size), bg + (255,))
	d = ImageDraw.Draw(img)
	for i in range(40):
		a = int(18 - i * 0.3)
		d.rectangle([i, i, size - 1 - i, size - 1 - i], outline=(a + 10, a + 20, a + 28, 255))
	return img, d


def make_daylight() -> None:
	img, d = card_base((28, 22, 10))
	cx = 256
	for i, y in enumerate([290, 250, 210, 170]):
		r = 110 - i * 6
		d.ellipse([cx - r, y - 38, cx + r, y + 38], fill=(210, 160, 40, 255), outline=(255, 220, 120, 255), width=4)
		d.ellipse([cx - r + 18, y - 18, cx + r - 18, y + 10], outline=(255, 230, 150, 180), width=2)
	d.rectangle([40, 430, 472, 490], fill=(12, 10, 6, 230))
	save(img, ROOT / "cards" / "daylight.png")


def make_body() -> None:
	img, d = card_base((12, 24, 32))
	d.ellipse([206, 70, 306, 170], fill=(70, 140, 160, 255), outline=(150, 220, 240, 255), width=3)
	d.polygon([(180, 170), (332, 170), (360, 360), (152, 360)], fill=(50, 110, 130, 255), outline=(140, 210, 230, 255))
	d.ellipse([220, 230, 270, 280], fill=(220, 70, 90, 255))
	d.ellipse([248, 230, 298, 280], fill=(220, 70, 90, 255))
	d.polygon([(220, 255), (298, 255), (259, 320)], fill=(220, 70, 90, 255))
	d.rectangle([40, 430, 472, 490], fill=(8, 14, 20, 230))
	save(img, ROOT / "cards" / "body.png")


def make_job() -> None:
	img, d = card_base((18, 22, 28))
	d.rounded_rectangle([140, 180, 372, 340], radius=18, fill=(90, 110, 130, 255), outline=(200, 210, 220, 255), width=4)
	d.rectangle([210, 150, 302, 190], fill=(70, 90, 110, 255), outline=(200, 210, 220, 255), width=3)
	d.ellipse([300, 120, 420, 240], fill=(30, 40, 50, 255), outline=(220, 180, 90, 255), width=5)
	d.line([(360, 180), (360, 145)], fill=(220, 180, 90, 255), width=4)
	d.line([(360, 180), (395, 180)], fill=(220, 180, 90, 255), width=4)
	d.rectangle([40, 430, 472, 490], fill=(10, 12, 16, 230))
	save(img, ROOT / "cards" / "job.png")


def slot_icon(name: str, draw_fn, bg=(16, 20, 26)) -> None:
	size = 256
	img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
	d = ImageDraw.Draw(img)
	d.ellipse([8, 8, 248, 248], fill=bg + (255,), outline=(80, 140, 160, 255), width=6)
	draw_fn(d)
	save(img, ROOT / "slots" / f"{name}.png")


def work_draw(d: ImageDraw.ImageDraw) -> None:
	d.rounded_rectangle([70, 100, 186, 170], radius=10, fill=(140, 150, 165, 255), outline=(230, 230, 240, 255), width=3)
	d.rectangle([105, 80, 151, 105], fill=(110, 120, 135, 255), outline=(230, 230, 240, 255), width=2)


def survival_draw(d: ImageDraw.ImageDraw) -> None:
	d.ellipse([78, 90, 128, 140], fill=(210, 60, 80, 255))
	d.ellipse([118, 90, 168, 140], fill=(210, 60, 80, 255))
	d.polygon([(78, 118), (168, 118), (123, 190)], fill=(210, 60, 80, 255))
	d.arc([48, 48, 208, 208], start=220, end=320, fill=(120, 210, 230, 255), width=5)


def growth_draw(d: ImageDraw.ImageDraw) -> None:
	d.rectangle([118, 150, 138, 200], fill=(90, 140, 70, 255))
	d.ellipse([90, 90, 140, 150], fill=(90, 180, 90, 255))
	d.ellipse([120, 70, 175, 130], fill=(70, 160, 80, 255))
	d.ellipse([70, 190, 186, 220], fill=(120, 90, 50, 255))


def main() -> None:
	make_daylight()
	make_body()
	make_job()
	slot_icon("work", work_draw, (20, 24, 30))
	slot_icon("survival", survival_draw, (28, 18, 14))
	slot_icon("growth", growth_draw, (14, 26, 18))
	(ROOT / "ATTRIBUTION.txt").write_text(
		"Procedural card/slot icons for Fitnessism opening desk.\n"
		"Optional CC0 SVGs may also exist under assets/cards and assets/slots.\n",
		encoding="utf-8",
	)
	print("done")


if __name__ == "__main__":
	main()
