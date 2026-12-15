"""Rebuild the app icon + menu logo from any photo.
Usage:  python3 tools/make_icons.py my_photo.jpg [centre_x centre_y]
(centre = the middle of the face in pixels; default = middle of the picture)
Needs:  pip install pillow
"""
import sys
from PIL import Image

src = Image.open(sys.argv[1]).convert("RGB")
cx = int(sys.argv[2]) if len(sys.argv) > 2 else src.width // 2
cy = int(sys.argv[3]) if len(sys.argv) > 3 else src.height // 2
face = min(src.size)          # use the biggest square that fits

def crop(side):
    side = min(side, min(src.size))
    x0 = max(0, min(src.width - side, cx - side // 2))
    y0 = max(0, min(src.height - side, cy - side // 2))
    return src.crop((x0, y0, x0 + side, y0 + side))

roomy = crop(int(face * 0.9))   # adaptive icon (Android trims the edges)
tight = crop(int(face * 0.7))   # logo + legacy icon
roomy.resize((432, 432), Image.LANCZOS).save("icons/icon_foreground_432.png")
tight.resize((192, 192), Image.LANCZOS).save("icons/icon_192.png")
tight.resize((512, 512), Image.LANCZOS).save("icons/logo.png")
tight.resize((512, 512), Image.LANCZOS).save("icon.png")
Image.new("RGB", (432, 432), (22, 110, 60)).save("icons/icon_background_432.png")
print("Icons updated.")
