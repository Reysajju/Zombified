#!/usr/bin/env python3
"""Paposh Zombie - level & data JSON generator.

Builds assets/data/*.json deterministically. The level grid uses a legend
of single characters so the design stays readable and diff-able.
"""
import json
import os

OUT = os.path.join(os.path.dirname(__file__), "..", "..", "assets", "data")

ROWS = 17          # rows 0..16; ground surface at row 15
COLS = 200
GROUND = 15

# legend (also written into the JSON for the Dart loader docs):
# '#' solid stone   'B' solid brick   'o' crate (solid)
# '=' one-way platform
# 'c' coin  'h' medkit  'a' ammo
# 'w' walker 'r' runner 'b' brute 'X' boss spawn
# 'P' player start  'S' checkpoint  'E' extraction door
# 'V' vine deco 'G' shop sign 'g' chai sign 'm' mart sign 'p' pole 'R' rickshaw deco
# '.' empty

grid = [['.' for _ in range(COLS)] for _ in range(ROWS)]

def fill(r0, r1, c0, c1, ch):
    for r in range(r0, r1 + 1):
        for c in range(c0, c1 + 1):
            grid[r][c] = ch

def put(r, c, ch):
    grid[r][c] = ch

SPAWNS = []
def spawn(r, c, ch):
    SPAWNS.append((r, c, ch))

# ---- base ground & side walls
fill(GROUND, 16, 0, COLS - 1, '#')
fill(0, 16, 0, 1, '#')           # left wall
fill(0, 16, COLS - 2, COLS - 1, '#')  # right wall

# ---- segment 1: street (cols 2..40)
put(GROUND - 1, 6, 'G'); put(GROUND - 2, 6, 'V')
put(GROUND - 1, 22, 'g'); put(GROUND - 2, 22, 'V')
put(GROUND - 1, 36, 'p')
put(GROUND - 1, 16, 'R')
# crates as jump obstacles
fill(GROUND - 1, GROUND - 1, 30, 31, 'o')
fill(GROUND - 2, GROUND - 2, 31, 31, 'o')

# ---- segment 2: shop ledges (cols 41..60)
fill(GROUND - 3, GROUND - 3, 41, 46, 'B')     # ledge tops at row 12
fill(GROUND - 4, GROUND - 1, 47, 47, 'B')     # divider wall down
fill(GROUND - 3, GROUND - 3, 48, 54, 'B')
fill(GROUND - 4, GROUND - 1, 55, 55, 'B')
fill(GROUND - 3, GROUND - 3, 56, 60, 'B')
put(GROUND - 2, 42, 'm'); put(GROUND - 3, 52, 'V')
spawn(GROUND - 1, 4, 'P')
for c in (12, 20, 28, 34):
    spawn(GROUND - 1, c, 'w')
for c in range(8, 40, 3):
    put(GROUND - 1, c, 'c')
spawn(GROUND - 4, 43, 'w'); spawn(GROUND - 4, 51, 'w')
spawn(GROUND - 4, 58, 'r')
for c in range(42, 46):
    put(GROUND - 4, c, 'c')
put(GROUND - 4, 50, 'a')
put(GROUND - 4, 57, 'c'); put(GROUND - 4, 59, 'c')

# ---- segment 3: rooftop climb (cols 61..96) via one-way platforms
fill(GROUND - 3, GROUND - 3, 61, 70, '=')     # row 12 platform
fill(GROUND - 5, GROUND - 5, 64, 73, '=')     # row 10
fill(GROUND - 7, GROUND - 7, 68, 80, '=')     # row 8  high roof
fill(GROUND - 3, GROUND - 1, 82, 82, 'B')     # descend step wall
# ---- apply deferred spawns (after all fills/pickups so nothing overwrites them)
spawn(GROUND - 4, 66, 'r')
spawn(GROUND - 6, 74, 'b')
spawn(GROUND - 1, 103, 'w')
spawn(GROUND - 1, 116, 'w'); spawn(GROUND - 1, 121, 'r'); spawn(GROUND - 1, 124, 'w')
spawn(GROUND - 1, 118, 'b')
spawn(GROUND - 1, 127, 'r'); spawn(GROUND - 1, 130, 'w'); spawn(GROUND - 1, 133, 'r')
spawn(GROUND - 4, 145, 'w')
spawn(GROUND - 6, 150, 'r')
spawn(GROUND - 1, 165, 'X')

# ---- pickups on the fixed layout
put(GROUND - 6, 78, 'c'); put(GROUND - 6, 79, 'c')
put(GROUND - 6, 70, 'h')
for c in range(63, 70):
    put(GROUND - 4, c, 'c')
for c in range(65, 72):
    put(GROUND - 6, c, 'c')
put(GROUND - 4, 62, 'a')
put(GROUND - 4, 63, 'V'); put(GROUND - 6, 72, 'V'); put(GROUND - 6, 77, 'V')

# ---- segment 4: checkpoint street (cols 97..110)
put(GROUND - 1, 99, 'S')
put(GROUND - 1, 105, 'a'); put(GROUND - 1, 107, 'h')
for c in range(101, 110, 2):
    put(GROUND - 1, c, 'c')
put(GROUND - 1, 109, 'p')

# ---- segment 5: wave arena (cols 111..136)
fill(GROUND - 1, GROUND - 1, 113, 113, 'o'); fill(GROUND - 2, GROUND - 2, 113, 113, 'o')
fill(GROUND - 1, GROUND - 1, 135, 135, 'o'); fill(GROUND - 2, GROUND - 2, 135, 135, 'o')
put(GROUND - 1, 112, 'h'); put(GROUND - 1, 126, 'a')
put(GROUND - 2, 114, 'V'); put(GROUND - 2, 128, 'V')
put(GROUND - 1, 117, 'R'); put(GROUND - 2, 120, 'G')
for c in range(115, 135, 3):
    put(GROUND - 1, c, 'c')

# ---- segment 6: rising approach (cols 137..152)
fill(GROUND - 1, GROUND - 1, 140, 140, 'o')
fill(GROUND - 3, GROUND - 3, 143, 147, 'B')
put(GROUND - 4, 144, 'c'); put(GROUND - 4, 146, 'c')
fill(GROUND - 5, GROUND - 5, 149, 152, '=')
put(GROUND - 6, 151, 'c')
put(GROUND - 2, 138, 'V')

# ---- segment 7: boss arena (cols 153..177)
put(GROUND - 1, 156, 'h'); put(GROUND - 1, 174, 'h')
put(GROUND - 1, 162, 'a')
put(GROUND - 2, 155, 'V'); put(GROUND - 2, 175, 'V')
fill(GROUND - 1, GROUND - 1, 178, 178, '#')     # boss gate base col
fill(0, GROUND - 2, 178, 178, 'B')              # gate wall above (opens on boss death)

# ---- segment 8: extraction (cols 179..198)
for c in range(180, 185):
    put(GROUND - 1, c, 'c')
put(GROUND - 1, 190, 'p'); put(GROUND - 2, 183, 'V')
put(GROUND - 1, 186, 'E')

# ---- apply deferred spawns LAST so nothing overwrites them
for r, c, ch in SPAWNS:
    grid[r][c] = ch

# ---- validation
rows_txt = [''.join(r) for r in grid]
assert all(len(r) == COLS for r in rows_txt), 'row length mismatch'
flat = ''.join(rows_txt)
for ch, need in [('P', 1), ('S', 1), ('E', 1), ('X', 1)]:
    assert flat.count(ch) == need, f'{ch} count {flat.count(ch)} != {need}'
print('spawns: w=%d r=%d b=%d coins=%d med=%d ammo=%d' % (
    flat.count('w'), flat.count('r'), flat.count('b'), flat.count('c'),
    flat.count('h'), flat.count('a')))

level = {
    "id": "level_01_paposh",
    "index": 1,
    "displayName": "Paposh Nagar - The Beginning",
    "area": "Paposh Nagar",
    "missionType": "escape",
    "briefing": ("The outbreak reached Paposh Nagar overnight. Fight through the "
                 "streets, climb the rooftops, and reach the extraction van before "
                 "the street falls. Watch your ammo - the Outbreak Brute guards the way out."),
    "objectives": [
        {"id": "fight_through", "text": "Fight through Paposh Nagar streets and rooftops", "type": "distance", "targetCol": 150},
        {"id": "kill_boss", "text": "Defeat the Outbreak Brute", "type": "killBoss"},
        {"id": "reach_extraction", "text": "Reach the extraction van", "type": "extraction"}
    ],
    "music": "music/level1.wav",
    "bossGateCol": 178,
    "extractionCol": 186,
    "spawnAheadDistance": 960,
    "maxActiveEnemies": 14,
    "starRules": {
        "complete": "finish the level",
        "noDeath": "no deaths (checkpoints used count as deaths)",
        "coins": "collect at least 90% of the coins"
    },
    "legend": {
        "#": "solid stone block", "B": "solid brick block", "o": "crate (solid)",
        "=": "one-way platform", "c": "coin", "h": "medkit", "a": "ammo box",
        "w": "walker spawn", "r": "runner spawn", "b": "brute spawn", "X": "boss spawn",
        "P": "player start", "S": "checkpoint", "E": "extraction door",
        "V": "vine deco", "G": "shop sign deco", "g": "chai sign deco", "m": "mart sign deco",
        "p": "utility pole deco", "R": "rickshaw deco", ".": "empty"
    },
    "grid": rows_txt,
}

weapons = [
    {
        "id": "pistol",
        "name": "Paposh Pistol",
        "damage": 12,
        "fireRate": 3.0,
        "magazine": 8,
        "reloadDuration": 1.0,
        "projectileSpeed": 620,
        "spread": 0.0,
        "range": 900,
        "autoFire": True,
        "reserveStart": 64,
        "ammoPickup": 24,
        "sfxShoot": "sfx/shoot.wav",
        "sfxReload": "sfx/reload.wav",
        "sfxEmpty": "sfx/empty.wav"
    }
]

enemies = [
    {
        "id": "walker", "name": "Walker", "sprite": "enemies/walker.png",
        "frames": 2, "size": [40, 48], "health": 30, "speed": 40,
        "damage": 10, "attackRange": 40, "attackCooldown": 0.9,
        "detectRange": 260, "xp": 10, "coinDrop": 5, "chanceCoinDrop": 0.5,
        "stepTime": 0.35
    },
    {
        "id": "runner", "name": "Runner", "sprite": "enemies/runner.png",
        "frames": 2, "size": [40, 48], "health": 18, "speed": 130,
        "damage": 8, "attackRange": 40, "attackCooldown": 0.7,
        "detectRange": 340, "xp": 15, "coinDrop": 8, "chanceCoinDrop": 0.6,
        "stepTime": 0.14
    },
    {
        "id": "brute", "name": "Brute", "sprite": "enemies/brute.png",
        "frames": 2, "size": [56, 62], "health": 120, "speed": 28,
        "damage": 25, "attackRange": 52, "attackCooldown": 1.2,
        "detectRange": 240, "xp": 40, "coinDrop": 25, "chanceCoinDrop": 1.0,
        "stepTime": 0.5
    },
    {
        "id": "boss", "name": "Outbreak Brute", "sprite": "enemies/boss.png",
        "frames": 6, "size": [84, 92], "health": 350, "speed": 34,
        "damage": 30, "attackRange": 90, "attackCooldown": 1.4,
        "detectRange": 400, "xp": 200, "coinDrop": 120, "chanceCoinDrop": 1.0,
        "dashSpeed": 260, "dashDamage": 34, "slamDamage": 40,
        "phase2At": 0.5, "stepTime": 0.4
    }
]

os.makedirs(os.path.join(OUT, 'levels'), exist_ok=True)
os.makedirs(os.path.join(OUT, 'enemies'), exist_ok=True)
os.makedirs(os.path.join(OUT, 'weapons'), exist_ok=True)
with open(os.path.join(OUT, 'levels', 'level_01.json'), 'w') as f:
    json.dump(level, f, indent=1)
with open(os.path.join(OUT, 'weapons', 'weapons.json'), 'w') as f:
    json.dump(weapons, f, indent=1)
with open(os.path.join(OUT, 'enemies', 'enemies.json'), 'w') as f:
    json.dump(enemies, f, indent=1)
print('level json done:', COLS, 'cols x', ROWS, 'rows')
