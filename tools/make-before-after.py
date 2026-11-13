"""Build the before/after banner for the README.

Takes the redacted stock-home shot and the new-home shot, and joins them side by side into one
2560x720 image with a thin divider, so GitHub renders a single "before -> after" figure.
"""
import sys
from PIL import Image

STOCK = r'D:\Projects v3\cleanyourtv-kivi-24h600gr\screenshots\00-stock.png'
NEW   = r'D:\Projects v3\cleanyourtv-kivi-24h600gr\screenshots\01-home.png'
OUT   = r'D:\Projects v3\cleanyourtv-kivi-24h600gr\screenshots\before-after.png'

div = 6
a = Image.open(STOCK).convert('RGB')
b = Image.open(NEW).convert('RGB')
# Normalise to the same height.
h = 720
a = a.resize((int(a.width * h / a.height), h))
b = b.resize((int(b.width * h / b.height), h))
w = a.width + div + b.width
canvas = Image.new('RGB', (w, h), (20, 20, 20))
canvas.paste(a, (0, 0))
canvas.paste(b, (a.width + div, 0))
canvas.save(OUT, 'PNG', optimize=True)
print(f'{OUT}: {canvas.size[0]}x{canvas.size[1]} ({w}x{h})')