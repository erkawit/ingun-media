"""Makes every icon of the app from design/logo.png: python3 design/icons.py (needs Pillow, NumPy and SciPy)."""
import os

import numpy as np
from PIL import Image
from scipy import ndimage

os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
logo = np.array(Image.open("design/logo.png").convert("RGBA"))
# The mark alone, without the name below it: the largest piece that hangs together.
parts, n = ndimage.label(logo[..., 3] > 24)
body = parts == 1 + np.argmax(ndimage.sum(np.ones_like(parts), parts, range(1, n + 1)))
alpha = np.where(body, logo[..., 3], 0)
# The drawing is solid; only its rim is soft.
inside = ndimage.binary_erosion(ndimage.binary_fill_holes(alpha > 200), iterations=2)
alpha[inside] = 255
# Half-clear pixels of the rim take the colour of the outline beside them.
near = ndimage.distance_transform_edt(~inside, return_distances=False, return_indices=True)
rim = (alpha > 0) & ~inside
logo[rim, :3] = logo[near[0], near[1]][rim, :3]
logo[..., 3] = alpha
logo[alpha == 0] = 0
mark = Image.fromarray(logo)
mark = mark.crop(mark.getbbox())


def icon(size, part=1.0, back=None):
    """The mark in the middle of a square, its longer side being [part] of it."""
    k = size * part / max(mark.size)
    # Premultiplied, so that no dark or light seam appears around it.
    m = mark.convert("RGBa").resize((max(1, round(mark.width * k)), max(1, round(mark.height * k))), Image.LANCZOS).convert("RGBA")
    out = Image.new("RGBA", (size, size), back or (0, 0, 0, 0))
    out.alpha_composite(m, ((size - m.width) // 2, (size - m.height) // 2))
    return out


icon(1024).save("design/logo-mark.png")
icon(384).save("assets/icon.png")
icon(128).save("installer/mac/resources/logo.png")
sizes = [16, 24, 32, 48, 64, 128, 256]
icon(256).save("windows/runner/resources/app_icon.ico", sizes=[(s, s) for s in sizes], append_images=[icon(s) for s in sizes[:-1]])
for s in (16, 32, 64, 128, 256, 512, 1024):
    icon(s, 0.88 if s > 32 else 0.96).save(f"macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_{s}.png")
for name, k in (("mdpi", 1), ("hdpi", 1.5), ("xhdpi", 2), ("xxhdpi", 3), ("xxxhdpi", 4)):
    d = f"android/app/src/main/res/mipmap-{name}/"
    icon(round(48 * k)).save(d + "ic_launcher.png")
    # Phones cut circles and other shapes out of the middle.
    icon(round(108 * k), 0.53).save(d + "ic_launcher_fg.png")
icon(147, 0.89, "white").convert("RGB").save("installer/wizard-small.bmp")
top, bottom = np.array([0x8E, 0x32, 0xF2]), np.array([0x20, 0x06, 0x8C])
t = np.linspace(0, 1, 628)[:, None, None]
page = Image.fromarray(np.broadcast_to(top + (bottom - top) * t, (628, 328, 3)).round().astype("uint8")).convert("RGBA")
page.alpha_composite(icon(230), (49, 185))
page.convert("RGB").save("installer/wizard.bmp")
