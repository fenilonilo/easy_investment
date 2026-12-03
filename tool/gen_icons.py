"""Gera ícone/logo do Finance Pro (ouro clássico) para todas as plataformas.

Uso: python tool/gen_icons.py   (requer Pillow). Rode da raiz do projeto.
"""
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

M = 2048  # master; tudo é desenhado em fração de M e reduzido com LANCZOS
INK = (26, 20, 6)  # 0xFF1A1406 (onBrand)
GOLD = [(255, 224, 138), (245, 181, 41), (201, 138, 4)]  # claro → primary → primaryDark


def _lerp(a, b, t):
    return tuple(round(x + (y - x) * t) for x, y in zip(a, b))


def _gold_fill():
    """Gradiente diagonal de 3 paradas + reflexo no canto superior."""
    n = 256  # gradiente suave: calcula pequeno e amplia
    g = Image.new("RGB", (n, n))
    px = g.load()
    for y in range(n):
        for x in range(n):
            t = (x + y) / (2 * n - 2)
            px[x, y] = _lerp(GOLD[0], GOLD[1], t * 2) if t < 0.5 else _lerp(GOLD[1], GOLD[2], t * 2 - 1)
    g = g.resize((M, M), Image.BICUBIC)
    glow = Image.new("L", (M, M), 0)
    ImageDraw.Draw(glow).ellipse((-0.35 * M, -0.45 * M, 0.75 * M, 0.45 * M), fill=90)
    glow = glow.filter(ImageFilter.GaussianBlur(M * 0.08))
    return Image.composite(Image.new("RGB", (M, M), (255, 255, 255)), g, glow)


def _mark(scale):
    """Barras ascendentes + linha de tendência com seta (máscaras L)."""
    s = lambda v: M / 2 + (v - 0.5) * M * scale  # noqa: E731  (fração → px, centrado)
    bars = Image.new("L", (M, M), 0)
    d = ImageDraw.Draw(bars)
    w, gap, base = 0.13, 0.065, 0.78
    for i, h in enumerate((0.16, 0.24, 0.32)):
        x0 = 0.25 + i * (w + gap)
        d.rounded_rectangle((s(x0), s(base - h), s(x0 + w), s(base)), radius=M * scale * 0.03, fill=255)

    line = Image.new("L", (M, M), 0)
    d = ImageDraw.Draw(line)
    pts = [(0.20, 0.50), (0.40, 0.36), (0.53, 0.45), (0.76, 0.22)]
    pp = [(s(x), s(y)) for x, y in pts]
    lw = round(M * scale * 0.065)
    d.line(pp, fill=255, width=lw, joint="curve")
    for p in pp[:-1]:
        r = lw / 2
        d.ellipse((p[0] - r, p[1] - r, p[0] + r, p[1] + r), fill=255)
    # ponta da seta, alinhada com o último segmento
    d.polygon([(s(0.84), s(0.14)), (s(0.68), s(0.18)), (s(0.80), s(0.30))], fill=255)
    return bars, line


def render(scale=1.0, rounded=True):
    """rounded=True: placa com cantos (transparente fora). False: sangrado (iOS/maskable)."""
    out = _gold_fill().convert("RGBA")
    bars, line = _mark(scale)
    ink = Image.new("RGBA", (M, M), INK + (255,))
    out = Image.composite(ink, out, bars.point(lambda v: v * 0.55))  # barras em tom de fundo
    out = Image.composite(ink, out, line)
    if rounded:
        mask = Image.new("L", (M, M), 0)
        ImageDraw.Draw(mask).rounded_rectangle((0, 0, M - 1, M - 1), radius=M * 0.28, fill=255)
        rim = Image.new("L", (M, M), 0)
        ImageDraw.Draw(rim).rounded_rectangle((0, 0, M - 1, M - 1), radius=M * 0.28, outline=110, width=round(M * 0.012))
        out = Image.composite(Image.new("RGBA", (M, M), (255, 240, 200, 255)), out, rim)
        out.putalpha(mask)
    return out


def save(img, path, size, rgb=False):
    path = Path(path)
    path.parent.mkdir(parents=True, exist_ok=True)
    im = img.resize((size, size), Image.LANCZOS)
    if rgb:  # iOS rejeita alpha no ícone
        im = im.convert("RGB")
    im.save(path, optimize=True)


if __name__ == "__main__":
    tile = render()
    bleed = render(scale=0.80, rounded=False)  # zona segura do maskable/adaptive
    full = render(rounded=False)

    save(tile, "assets/images/logo.png", 512)

    for d, px in {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}.items():
        save(tile, f"android/app/src/main/res/mipmap-{d}/ic_launcher.png", px)
    # splash nativo Android: logo 288dp no centro (densidade xxxhdpi = 4x → 4x reduz bem)
    for d, px in {"mdpi": 96, "hdpi": 144, "xhdpi": 192, "xxhdpi": 288, "xxxhdpi": 384}.items():
        save(tile, f"android/app/src/main/res/drawable-{d}/launch_logo.png", px)

    save(tile, "web/favicon.png", 64)
    save(tile, "web/icons/Icon-192.png", 192)
    save(tile, "web/icons/Icon-512.png", 512)
    save(bleed, "web/icons/Icon-maskable-192.png", 192)
    save(bleed, "web/icons/Icon-maskable-512.png", 512)

    ios = Path("ios/Runner/Assets.xcassets/AppIcon.appiconset")
    for f in ios.glob("Icon-App-*.png"):
        pts, mult = f.stem.removeprefix("Icon-App-").split("@")
        save(full, f, round(float(pts.split("x")[0]) * int(mult[:-1])), rgb=True)
    li = Path("ios/Runner/Assets.xcassets/LaunchImage.imageset")
    for name, px in {"LaunchImage.png": 96, "LaunchImage@2x.png": 192, "LaunchImage@3x.png": 288}.items():
        save(tile, li / name, px)

    for p, px in {"macos/Runner/Assets.xcassets/AppIcon.appiconset": None}.items():
        for f in Path(p).glob("*.png"):
            save(tile, f, Image.open(f).size[0])
    ico = tile.resize((256, 256), Image.LANCZOS)
    ico.save("windows/runner/resources/app_icon.ico", sizes=[(16, 16), (32, 32), (48, 48), (64, 64), (128, 128), (256, 256)])
    print("ok")
