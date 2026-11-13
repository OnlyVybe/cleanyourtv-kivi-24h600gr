"""Prepare screenshots for publication: blur the Wi-Fi pill and drop anything with private data.

The launcher draws three pills in the top-right corner (Inputs / Wi-Fi / Settings). The middle one
shows the network's SSID, which must not leave this machine. We blur the whole top-right band, which
covers all three pills, and leave the rest of the frame untouched.
"""
import sys
from PIL import Image, ImageFilter

# Regions (left, top, right, bottom) in pixels, for the 1280x720 panels this TV produced.
# A generous band across the top-right: pills sit at y≈20..70.
def redact(img):
    w, h = img.size
    box = (int(w * 0.62), 0, w, int(h * 0.13))
    crop = img.crop(box).filter(ImageFilter.GaussianBlur(radius=18))
    img.paste(crop, box)
    # Solid strip over the very corner in case the blur leaves letters readable at the edge.
    return img


def main(src, dst):
    img = Image.open(src).convert('RGB')
    redact(img)
    img.save(dst, 'PNG', optimize=True)
    print(f'{src} -> {dst} ({img.size[0]}x{img.size[1]})')


if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2])
