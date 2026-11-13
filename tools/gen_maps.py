"""One-off generator for the Phase 2 Tiled Lua maps (town.lua, dungeon.lua).

Hand-writing a few hundred GIDs and object pixel-coordinates directly in Lua
is error-prone, so this script builds the grids in Python and emits the Lua
table text STI expects (same shape as STI's tests/ortho.lua fixture).

Run: python tools/gen_maps.py
Produces: assets/maps/town.lua, assets/maps/dungeon.lua
"""
TILE = 32

TILESET = """  tilesets = {
    {
      name = "tileset",
      firstgid = 1,
      tilewidth = 32,
      tileheight = 32,
      spacing = 0,
      margin = 0,
      columns = 7,
      image = "../tilesets/tileset.png",
      imagewidth = 224,
      imageheight = 32,
      tileoffset = { x = 0, y = 0 },
      grid = { orientation = "orthogonal", width = 32, height = 32 },
      properties = {},
      terrains = {},
      tilecount = 7,
      tiles = {}
    }
  },
"""

# Tile GIDs
GRASS, DIRT, WALL, FLOWER, DFLOOR, DWALL, WARP = 1, 2, 3, 4, 5, 6, 7


def grid(w, h, fill=0):
    return [[fill for _ in range(w)] for _ in range(h)]


def fmt_layer_data(g, w, h):
    rows = []
    for y in range(h):
        rows.append("        " + ", ".join(str(g[y][x]) for x in range(w)) + ",")
    return "\n".join(rows)


def tilelayer(id_, name, w, h, g):
    return f"""    {{
      type = "tilelayer",
      id = {id_},
      name = "{name}",
      x = 0,
      y = 0,
      width = {w},
      height = {h},
      visible = true,
      opacity = 1,
      offsetx = 0,
      offsety = 0,
      properties = {{}},
      encoding = "lua",
      data = {{
{fmt_layer_data(g, w, h)}
      }}
    }}"""


def fmt_props(props):
    if not props:
        return "{}"
    parts = []
    for k, v in props.items():
        if isinstance(v, str):
            parts.append(f'{k} = "{v}"')
        elif isinstance(v, bool):
            parts.append(f"{k} = {'true' if v else 'false'}")
        else:
            parts.append(f"{k} = {v}")
    return "{ " + ", ".join(parts) + " }"


def obj(id_, tx, ty, otype, name="", tw=1, th=1, props=None):
    x = (tx - 1) * TILE
    y = (ty - 1) * TILE
    return f"""        {{
          id = {id_},
          name = "{name}",
          type = "{otype}",
          shape = "rectangle",
          x = {x},
          y = {y},
          width = {tw * TILE},
          height = {th * TILE},
          rotation = 0,
          visible = true,
          properties = {fmt_props(props or {})}
        }}"""


def objectgroup(id_, name, objects, visible=True):
    body = ",\n".join(objects) if objects else ""
    return f"""    {{
      type = "objectgroup",
      id = {id_},
      name = "{name}",
      visible = {"true" if visible else "false"},
      opacity = 1,
      offsetx = 0,
      offsety = 0,
      draworder = "topdown",
      properties = {{}},
      objects = {{
{body}
      }}
    }}"""


def write_map(path, w, h, layers_lua, nextobjectid):
    layers_body = ",\n".join(layers_lua)
    text = f"""return {{
  version = "1.2",
  luaversion = "5.1",
  tiledversion = "1.2.2",
  orientation = "orthogonal",
  renderorder = "right-down",
  width = {w},
  height = {h},
  tilewidth = 32,
  tileheight = 32,
  nextlayerid = {len(layers_lua) + 1},
  nextobjectid = {nextobjectid},
  properties = {{}},
{TILESET}  layers = {{
{layers_body}
  }}
}}
"""
    with open(path, "w", newline="\n") as f:
        f.write(text)
    print("wrote", path)


# ---------------------------------------------------------------- town ----
TW, TH = 24, 14
ground = grid(TW, TH, GRASS)
collision = grid(TW, TH, 0)
decor = grid(TW, TH, 0)

for x in range(TW):
    collision[0][x] = WALL
    collision[TH - 1][x] = WALL
for y in range(TH):
    collision[y][0] = WALL
    collision[y][TW - 1] = WALL

# dirt path: spawn corridor down then across to the cave entrance
for y in range(2, 4):
    ground[y][3] = DIRT
for x in range(3, 19):
    ground[3][x] = DIRT

# cliff face behind the cave entrance (tx 19-21, ty 2 -> row index 1)
# collision layer renders its own tile on top of ground, so ground stays grass
for x in (18, 19, 20):
    collision[1][x] = WALL

# cave entrance / warp tile (tx 20, ty 4 -> row index 3)
ground[3][19] = WARP

# flowers
for (tx, ty) in [(8, 9), (14, 10), (17, 8), (10, 11)]:
    decor[ty - 1][tx - 1] = FLOWER

town_objects = [
    obj(1, 20, 4, "warp", name="to_dungeon",
        props={"target_map": "dungeon", "target_x": 2, "target_y": 6}),
    obj(2, 6, 6, "npc", name="Old Man",
        props={"dialogue": "Beware the slimes in the cave to the east... they hit harder than they look!"}),
]

town_layers = [
    tilelayer(1, "ground", TW, TH, ground),
    tilelayer(2, "decor", TW, TH, decor),
    tilelayer(3, "collision", TW, TH, collision),
    objectgroup(4, "objects", town_objects, visible=False),
]
write_map("assets/maps/town.lua", TW, TH, town_layers, nextobjectid=3)

# -------------------------------------------------------------- dungeon ----
DW, DH = 18, 12
dground = grid(DW, DH, DFLOOR)
dcollision = grid(DW, DH, 0)
ddecor = grid(DW, DH, 0)

for x in range(DW):
    dcollision[0][x] = DWALL
    dcollision[DH - 1][x] = DWALL
for y in range(DH):
    dcollision[y][0] = DWALL
    dcollision[y][DW - 1] = DWALL

# entrance gap on the west wall (tx 1, ty 6 -> row index 5)
dcollision[5][0] = 0
dground[5][0] = WARP

# a couple of interior pillars
for (tx, ty) in [(8, 4), (9, 4), (8, 8), (9, 8)]:
    dcollision[ty - 1][tx - 1] = DWALL
    dground[ty - 1][tx - 1] = DFLOOR

dungeon_objects = [
    obj(1, 1, 6, "warp", name="to_town",
        props={"target_map": "town", "target_x": 4, "target_y": 4}),
    obj(2, 2, 2, "encounter_zone", name="floor",
        tw=DW - 3, th=DH - 3,
        props={"rate": 0.12, "enemy": "slime"}),
]

dungeon_layers = [
    tilelayer(1, "ground", DW, DH, dground),
    tilelayer(2, "decor", DW, DH, ddecor),
    tilelayer(3, "collision", DW, DH, dcollision),
    objectgroup(4, "objects", dungeon_objects, visible=False),
]
write_map("assets/maps/dungeon.lua", DW, DH, dungeon_layers, nextobjectid=3)
