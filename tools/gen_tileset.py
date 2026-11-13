"""One-off generator for the Phase 2 placeholder tileset PNG.

No PIL available in this environment, so this writes a raw, uncompressed-zlib
PNG by hand (signature + IHDR + IDAT + IEND, each with CRC32).

Run: python tools/gen_tileset.py
Produces: assets/tilesets/tileset.png (7 tiles, 32x32 each, laid out in a row)
"""
import struct
import zlib

TILE = 32
COUNT = 7
W, H = TILE * COUNT, TILE

def blank():
    return [[(0, 0, 0, 0) for _ in range(W)] for _ in range(H)]

px = blank()

def fill_tile(idx, color):
    x0 = idx * TILE
    for y in range(TILE):
        for x in range(x0, x0 + TILE):
            px[y][x] = color

def border(idx, color, w=1):
    x0 = idx * TILE
    for y in range(TILE):
        for x in range(x0, x0 + TILE):
            if x < x0 + w or x >= x0 + TILE - w or y < w or y >= TILE - w:
                px[y][x] = color

def dot(idx, cx, cy, r, color):
    x0 = idx * TILE
    for y in range(TILE):
        for x in range(TILE):
            if (x - cx) ** 2 + (y - cy) ** 2 <= r * r:
                px[y][x0 + x] = color

def hline(idx, y, color):
    x0 = idx * TILE
    for x in range(TILE):
        px[y][x0 + x] = color

def pixel(idx, x, y, color):
    x0 = idx * TILE
    px[y][x0 + x] = color

# 0: grass (ground, walkable)
fill_tile(0, (46, 107, 43, 255))
border(0, (36, 90, 34, 255))
for (dx, dy) in [(6, 7), (22, 10), (12, 20), (25, 24), (4, 26)]:
    dot(0, dx, dy, 1, (36, 90, 34, 255))

# 1: dirt path (ground, walkable)
fill_tile(1, (142, 110, 70, 255))
border(1, (112, 86, 54, 255))
for (dx, dy) in [(5, 9), (18, 5), (24, 18), (9, 23), (15, 14)]:
    dot(1, dx, dy, 1, (112, 86, 54, 255))

# 2: stone wall (collision)
fill_tile(2, (96, 92, 92, 255))
border(2, (54, 51, 51, 255), w=2)
for by in (11, 21):
    hline(2, by, (54, 51, 51, 255))
for bx in (8, 24):
    for y in range(0, 11):
        pixel(2, bx, y, (54, 51, 51, 255))
for bx in (0, 16):
    for y in range(11, 21):
        pixel(2, bx + 0, y, (54, 51, 51, 255)) if bx == 0 else None
    for y in range(11, 21):
        pixel(2, 16, y, (54, 51, 51, 255))
for bx in (8, 24):
    for y in range(21, 32):
        pixel(2, bx, y, (54, 51, 51, 255))

# 3: flower decor (drawn over grass, walkable)
fill_tile(3, (46, 107, 43, 255))
border(3, (36, 90, 34, 255))
dot(3, 16, 16, 3, (235, 210, 60, 255))
for (dx, dy) in [(16, 10), (16, 22), (10, 16), (22, 16)]:
    dot(3, dx, dy, 2, (225, 110, 160, 255))

# 4: dungeon floor (ground, walkable)
fill_tile(4, (58, 56, 70, 255))
border(4, (40, 38, 50, 255))
for (dx, dy) in [(7, 9), (21, 12), (13, 22), (26, 25)]:
    dot(4, dx, dy, 1, (40, 38, 50, 255))

# 5: dungeon wall (collision)
fill_tile(5, (44, 32, 52, 255))
border(5, (24, 16, 30, 255), w=2)
for by in (11, 21):
    hline(5, by, (24, 16, 30, 255))
for y in range(0, 11):
    pixel(5, 8, y, (24, 16, 30, 255))
    pixel(5, 24, y, (24, 16, 30, 255))
for y in range(11, 21):
    pixel(5, 16, y, (24, 16, 30, 255))
for y in range(21, 32):
    pixel(5, 8, y, (24, 16, 30, 255))
    pixel(5, 24, y, (24, 16, 30, 255))

# 6: warp marker (drawn on ground tiles that lead to another map)
fill_tile(6, (142, 110, 70, 255))
border(6, (112, 86, 54, 255))
for r, col in [(13, (170, 70, 210, 255)), (9, (205, 130, 235, 255)), (5, (235, 220, 250, 255))]:
    dot(6, 16, 16, r, col)

def write_png(path, pixels, w, h):
    def chunk(tag, data):
        c = tag + data
        return struct.pack(">I", len(data)) + c + struct.pack(">I", zlib.crc32(c) & 0xffffffff)

    sig = b"\x89PNG\r\n\x1a\n"
    ihdr = struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0)
    raw = bytearray()
    for row in pixels:
        raw.append(0)  # no filter
        for (r, g, b, a) in row:
            raw += bytes((r, g, b, a))
    idat = zlib.compress(bytes(raw), 9)
    with open(path, "wb") as f:
        f.write(sig)
        f.write(chunk(b"IHDR", ihdr))
        f.write(chunk(b"IDAT", idat))
        f.write(chunk(b"IEND", b""))

write_png("assets/tilesets/tileset.png", px, W, H)
print("wrote assets/tilesets/tileset.png", W, "x", H)
