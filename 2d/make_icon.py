import math, struct, zlib
from pathlib import Path

W, H = 512, 512
buf = bytearray(W * H * 4)

def px(x, y, r, g, b, a=255):
    if 0 <= x < W and 0 <= y < H:
        i = (y * W + x) * 4
        buf[i], buf[i + 1], buf[i + 2], buf[i + 3] = r, g, b, a

def circle(cx, cy, rad, col):
    r2 = rad * rad
    for y in range(int(cy - rad - 1), int(cy + rad + 2)):
        for x in range(int(cx - rad - 1), int(cx + rad + 2)):
            if (x - cx) ** 2 + (y - cy) ** 2 <= r2:
                px(x, y, *col)

def poly(pts, col):
    ys = [p[1] for p in pts]
    for y in range(max(0, int(min(ys))), min(H - 1, int(max(ys)) + 1)):
        xs = []
        for i in range(len(pts)):
            x1, y1 = pts[i]
            x2, y2 = pts[(i + 1) % len(pts)]
            if (y1 <= y < y2) or (y2 <= y < y1):
                xs.append(x1 + (y - y1) * (x2 - x1) / (y2 - y1))
        xs.sort()
        for k in range(0, len(xs) - 1, 2):
            for x in range(max(0, int(xs[k])), min(W, int(xs[k + 1]) + 1)):
                px(x, y, *col)

# 1. Тёмно-синий градиентный фон
for y in range(H):
    for x in range(W):
        d = min(1.0, math.hypot((x - 256) / 256.0, (y - 256) / 256.0))
        px(x, y, int(34 * (1 - d) + 11 * d), int(48 * (1 - d) + 14 * d), int(84 * (1 - d) + 24 * d))

# 2. Рунический клинок по диагонали
poly([(115, 397), (132, 414), (412, 134), (418, 94), (378, 100)], (226, 238, 252))
poly([(124, 405), (132, 414), (412, 134), (418, 94)], (125, 211, 252))
poly([(125, 345), (195, 415), (183, 427), (113, 357)], (234, 179, 8))
poly([(95, 417), (125, 387), (137, 399), (107, 429)], (120, 53, 15))
circle(98, 426, 16, (234, 179, 8))

# 3. Королевский щит с золотой каймой
poly([(146, 118), (366, 118), (366, 270), (256, 418), (146, 270)], (234, 179, 8))
poly([(164, 134), (348, 134), (348, 262), (256, 394), (164, 262)], (30, 58, 138))
poly([(256, 134), (348, 134), (348, 262), (256, 394)], (23, 37, 84))

# 4. Рыцарский шлем, алый плюмаж и золотое забрало
poly([(256, 136), (195, 118), (182, 168), (235, 165)], (220, 38, 38))
circle(256, 232, 66, (15, 23, 42))
circle(256, 232, 58, (148, 163, 184))
poly([(256, 174), (314, 232), (256, 290)], (100, 116, 139))
poly([(212, 222), (300, 222), (294, 238), (218, 238)], (15, 23, 42))
poly([(222, 227), (290, 227), (288, 233), (224, 233)], (250, 204, 21))
poly([(249, 176), (263, 176), (263, 286), (249, 286)], (234, 179, 8))

raw = b"".join(b"\x00" + bytes(buf[y * W * 4:(y + 1) * W * 4]) for y in range(H))
chunk = lambda tag, d: struct.pack(">I", len(d)) + tag + d + struct.pack(">I", zlib.crc32(tag + d) & 0xFFFFFFFF)
png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", W, H, 8, 6, 0, 0, 0)) + chunk(b"IDAT", zlib.compress(raw, 6)) + chunk(b"IEND", b"")

out = Path(r"C:\Projects\chaosvale\icon.png")
out.write_bytes(png)
print("Иконка создана:", out)
