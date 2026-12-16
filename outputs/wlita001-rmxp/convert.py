from pathlib import Path
import hashlib
import json
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[2]
WORK = Path(__file__).resolve().parent
SOURCE = ROOT / 'Graphics/Autotiles/W李塔001.png'
TARGET = ROOT / 'Graphics/Autotiles/W李塔001_RMXP河流.png'
before = hashlib.sha256(SOURCE.read_bytes()).hexdigest()
src = Image.open(SOURCE).convert('RGBA')
out = Image.new('RGBA', (96, 128))
# XP's lower 3x3 tiles: outer corners, straight banks, and full interior.
out.paste(src.crop((0, 0, 96, 96)), (0, 32))
# Four concave corners. The source's large hole is centred at (192,64).
corner_sources = [(192, 64), (176, 64), (192, 48), (176, 48)]
for (sx, sy), (dx, dy) in zip(corner_sources, [(64, 0), (80, 0), (64, 16), (80, 16)]):
    out.paste(src.crop((sx, sy, sx + 16, sy + 16)), (dx, dy))
# Representative isolated tile, assembled from the four exterior corners.
for (sx, sy), (dx, dy) in zip([(0, 0), (80, 0), (0, 80), (80, 80)], [(0, 0), (16, 0), (0, 16), (16, 16)]):
    out.paste(src.crop((sx, sy, sx + 16, sy + 16)), (dx, dy))
out.save(TARGET)

# Render using XP's 16x16 quadrant selection, including diagonal neighbours.
def tile(cells, x, y):
    result = Image.new('RGBA', (32, 32))
    for qx, qy in [(0, 0), (1, 0), (0, 1), (1, 1)]:
        hx, vy = (-1 if qx == 0 else 1), (-1 if qy == 0 else 1)
        h, v = (x + hx, y) in cells, (x, y + vy) in cells
        diagonal = (x + hx, y + vy) in cells
        sx = (32 if qx == 0 else 48) if h else (0 if qx == 0 else 80)
        sy = (64 if qy == 0 else 80) if v else (32 if qy == 0 else 112)
        if h and v and not diagonal:
            sx, sy = 64 + qx * 16, qy * 16
        result.paste(out.crop((sx, sy, sx + 16, sy + 16)), (qx * 16, qy * 16))
    return result

cells = set()
# Broad water with an island and a bay, narrow bent river, isolated puddles.
cells |= {(x, y) for y in range(1, 8) for x in range(1, 10)}
cells -= {(x, y) for x in range(4, 6) for y in range(3, 5)}
cells -= {(x, y) for x in range(8, 10) for y in range(5, 8)}
cells |= {(x, 2) for x in range(12, 18)}
cells |= {(15, y) for y in range(2, 8)}
cells |= {(x, 7) for x in range(12, 16)}
cells |= {(12, 5), (18, 5), (18, 6), (18, 7)}
preview = Image.new('RGBA', (640, 288), (129, 139, 120, 255))
draw = ImageDraw.Draw(preview)
for y in range(9):
    for x in range(20):
        if (x + y) % 2:
            draw.rectangle((x * 32, y * 32, x * 32 + 31, y * 32 + 31), fill=(140, 149, 132, 255))
for x, y in cells:
    preview.alpha_composite(tile(cells, x, y), (x * 32, y * 32))
preview.convert('RGB').resize((1280, 576), Image.Resampling.NEAREST).save(WORK / '铺设预览.png')
checker = Image.new('RGBA', out.size, (170, 170, 170, 255))
d = ImageDraw.Draw(checker)
for y in range(0, 128, 8):
    for x in range(0, 96, 8):
        if (x // 8 + y // 8) % 2:
            d.rectangle((x, y, x + 7, y + 7), fill=(210, 210, 210, 255))
checker.alpha_composite(out)
checker.resize((384, 512), Image.Resampling.NEAREST).save(WORK / '元件放大预览.png')
assert Image.open(TARGET).size == (96, 128)
assert Image.open(TARGET).mode == 'RGBA'
assert hashlib.sha256(SOURCE.read_bytes()).hexdigest() == before
assert set(out.getdata()) <= set(src.getdata()) | {(0, 0, 0, 0)}
report = {'source': str(SOURCE), 'output': str(TARGET), 'size': [96, 128], 'frames': 1, 'source_sha256': before, 'source_unchanged': True, 'method': 'Exact pixel crops only; no recolouring, scaling or generation. First 256x192 source group; unused parent tile transparent.', 'concave_corner_sources': corner_sources}
(WORK / 'conversion.json').write_text(json.dumps(report, ensure_ascii=False, indent=2), encoding='utf-8')
print(json.dumps(report, ensure_ascii=True))
