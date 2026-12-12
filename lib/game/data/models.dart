import 'package:flame/game.dart' show Vector2;

import 'package:flutter/services.dart' show rootBundle;
import 'dart:convert';

/// Data-driven content models: weapons, enemies and the level grid.
///
/// All tuning numbers live in assets/data/*.json so designers can balance the
/// game without touching engine code. Loaders validate required fields and
/// throw [DataLoadException] with a descriptive message on invalid data.

class DataLoadException implements Exception {
  DataLoadException(this.message);
  final String message;
  @override
  String toString() => 'DataLoadException: $message';
}

// ---------------------------------------------------------------- weapon

class WeaponDef {
  const WeaponDef({
    required this.id,
    required this.name,
    required this.damage,
    required this.fireRate,
    required this.magazine,
    required this.reloadDuration,
    required this.projectileSpeed,
    required this.spread,
    required this.range,
    required this.autoFire,
    required this.reserveStart,
    required this.ammoPickup,
    required this.sfxShoot,
    required this.sfxReload,
    required this.sfxEmpty,
  });

  final String id;
  final String name;
  final double damage;
  final double fireRate; // shots per second
  final int magazine;
  final double reloadDuration; // seconds
  final double projectileSpeed;
  final double spread;
  final double range;
  final bool autoFire;
  final int reserveStart;
  final int ammoPickup;
  final String sfxShoot;
  final String sfxReload;
  final String sfxEmpty;

  factory WeaponDef.fromJson(Map<String, dynamic> j) {
    _require(j, ['id', 'name', 'damage', 'fireRate', 'magazine'], 'weapon');
    return WeaponDef(
      id: j['id'] as String,
      name: j['name'] as String,
      damage: (j['damage'] as num).toDouble(),
      fireRate: (j['fireRate'] as num).toDouble(),
      magazine: j['magazine'] as int,
      reloadDuration: (j['reloadDuration'] as num? ?? 1.0).toDouble(),
      projectileSpeed: (j['projectileSpeed'] as num? ?? 600).toDouble(),
      spread: (j['spread'] as num? ?? 0).toDouble(),
      range: (j['range'] as num? ?? 900).toDouble(),
      autoFire: j['autoFire'] as bool? ?? true,
      reserveStart: j['reserveStart'] as int? ?? 64,
      ammoPickup: j['ammoPickup'] as int? ?? 24,
      sfxShoot: j['sfxShoot'] as String? ?? 'sfx/shoot.wav',
      sfxReload: j['sfxReload'] as String? ?? 'sfx/reload.wav',
      sfxEmpty: j['sfxEmpty'] as String? ?? 'sfx/empty.wav',
    );
  }
}

// ---------------------------------------------------------------- enemy

class EnemyDef {
  const EnemyDef({
    required this.id,
    required this.name,
    required this.sprite,
    required this.frames,
    required this.size,
    required this.health,
    required this.speed,
    required this.damage,
    required this.attackRange,
    required this.attackCooldown,
    required this.detectRange,
    required this.xp,
    required this.coinDrop,
    required this.chanceCoinDrop,
    required this.stepTime,
    this.dashSpeed,
    this.dashDamage,
    this.slamDamage,
    this.phase2At,
  });

  final String id;
  final String name;
  final String sprite;
  final int frames;
  final List<double> size; // [w, h]
  final double health;
  final double speed;
  final double damage;
  final double attackRange;
  final double attackCooldown;
  final double detectRange;
  final double xp;
  final double coinDrop;
  final double chanceCoinDrop;
  final double stepTime;
  final double? dashSpeed;
  final double? dashDamage;
  final double? slamDamage;
  final double? phase2At;

  bool get isBoss => id == 'boss';

  Vector2 get worldSize =>
      Vector2(size[0], size[1]);

  factory EnemyDef.fromJson(Map<String, dynamic> j) {
    _require(j, ['id', 'name', 'sprite', 'health', 'speed'], 'enemy');
    final frames = j['frames'] as int? ?? 2;
    final sizeList = (j['size'] as List).cast<num>();
    return EnemyDef(
      id: j['id'] as String,
      name: j['name'] as String,
      sprite: j['sprite'] as String,
      frames: frames,
      size: [sizeList[0].toDouble(), sizeList[1].toDouble()],
      health: (j['health'] as num).toDouble(),
      speed: (j['speed'] as num).toDouble(),
      damage: (j['damage'] as num).toDouble(),
      attackRange: (j['attackRange'] as num? ?? 40).toDouble(),
      attackCooldown: (j['attackCooldown'] as num? ?? 1.0).toDouble(),
      detectRange: (j['detectRange'] as num? ?? 250).toDouble(),
      xp: (j['xp'] as num? ?? 10).toDouble(),
      coinDrop: (j['coinDrop'] as num? ?? 0).toDouble(),
      chanceCoinDrop: (j['chanceCoinDrop'] as num? ?? 0).toDouble(),
      stepTime: (j['stepTime'] as num? ?? 0.3).toDouble(),
      dashSpeed: (j['dashSpeed'] as num?)?.toDouble(),
      dashDamage: (j['dashDamage'] as num?)?.toDouble(),
      slamDamage: (j['slamDamage'] as num?)?.toDouble(),
      phase2At: (j['phase2At'] as num?)?.toDouble(),
    );
  }
}

// ---------------------------------------------------------------- level

class ObjectiveDef {
  const ObjectiveDef({
    required this.id,
    required this.text,
    required this.type,
    this.targetCol,
  });
  final String id;
  final String text;
  final String type; // distance | killBoss | extraction
  final int? targetCol;
}

enum PickupKind { coin, medkit, ammo }

class SpawnMarker {
  const SpawnMarker(this.enemyId, this.col, this.row);
  final String enemyId;
  final int col;
  final int row;
}

class DecoMarker {
  const DecoMarker(this.asset, this.col, this.row, this.behind);
  final String asset;
  final int col;
  final int row;
  /// Deco drawn behind gameplay entities (vines, poles) vs in front (none yet).
  final bool behind;
}

class LevelDef {
  LevelDef({
    required this.id,
    required this.index,
    required this.displayName,
    required this.area,
    required this.missionType,
    required this.briefing,
    required this.objectives,
    required this.music,
    required this.grid,
    required this.legend,
    required this.playerStart,
    required this.checkpoint,
    required this.extractionCol,
    required this.bossGateCol,
    required this.spawns,
    required this.pickups,
    required this.decos,
    required this.coinTotal,
    required this.spawnAheadDistance,
    required this.maxActiveEnemies,
  });

  final String id;
  final int index;
  final String displayName;
  final String area;
  final String missionType;
  final String briefing;
  final List<ObjectiveDef> objectives;
  final String music;
  final List<String> grid;
  final Map<String, String> legend;
  final Vector2 playerStart;
  final int checkpoint;
  final int extractionCol;
  final int bossGateCol;
  final List<SpawnMarker> spawns;
  final List<(PickupKind, int col, int row)> pickups;
  final List<DecoMarker> decos;
  final int coinTotal;
  final double spawnAheadDistance;
  final int maxActiveEnemies;

  static const _tile = 32.0;

  static Future<dynamic> _readJson(String assetPath) async {
    final raw = await rootBundle.loadString(assetPath);
    return jsonDecode(raw);
  }

  /// Accepts either a bare JSON array or a map with the given list key.
  static List _asList(dynamic data, String key, String file) {
    if (data is List) return data;
    if (data is Map && data[key] is List) return data[key] as List;
    throw DataLoadException('$file: expected a JSON array or {"$key": []}');
  }

  static Future<List<WeaponDef>> loadWeapons() async {
    const file = 'assets/data/weapons/weapons.json';
    final list = _asList(await _readJson(file), 'weapons', file);
    return list
        .map((w) => WeaponDef.fromJson(w as Map<String, dynamic>))
        .toList(growable: false);
  }

  static Future<List<EnemyDef>> loadEnemies() async {
    const file = 'assets/data/enemies/enemies.json';
    final list = _asList(await _readJson(file), 'enemies', file);
    return list
        .map((w) => EnemyDef.fromJson(w as Map<String, dynamic>))
        .toList(growable: false);
  }

  static Future<LevelDef> load(String path) async {
    final j = await _readJson(path);
    _require(j, ['id', 'displayName', 'grid', 'objectives'], 'level');
    final grid = (j['grid'] as List).cast<String>();
    final width = grid.first.length;
    if (grid.any((r) => r.length != width)) {
      throw DataLoadException('${j['id']}: grid rows have unequal length');
    }

    Vector2? playerStart;
    var checkpoint = 0;
    var extractionCol = 0;
    final spawns = <SpawnMarker>[];
    final pickups = <(PickupKind, int, int)>[];
    final decos = <DecoMarker>[];
    var coinTotal = 0;

    for (var row = 0; row < grid.length; row++) {
      for (var col = 0; col < width; col++) {
        final ch = grid[row][col];
        switch (ch) {
          case 'P':
            playerStart = Vector2(col * _tile, row * _tile);
          case 'S':
            checkpoint = col;
          case 'E':
            extractionCol = col;
          case 'w':
            spawns.add(SpawnMarker('walker', col, row));
          case 'r':
            spawns.add(SpawnMarker('runner', col, row));
          case 'b':
            spawns.add(SpawnMarker('brute', col, row));
          case 'X':
            spawns.add(SpawnMarker('boss', col, row));
          case 'c':
            pickups.add((PickupKind.coin, col, row));
            coinTotal++;
          case 'h':
            pickups.add((PickupKind.medkit, col, row));
          case 'a':
            pickups.add((PickupKind.ammo, col, row));
          case 'V':
            decos.add(DecoMarker(
                'props/vine_${(col % 2).toString()}.png', col, row, true));
          case 'G':
            decos.add(DecoMarker('props/sign_general.png', col, row, false));
          case 'g':
            decos.add(DecoMarker('props/sign_chai.png', col, row, false));
          case 'm':
            decos.add(DecoMarker('props/sign_zmart.png', col, row, false));
          case 'p':
            decos.add(DecoMarker('props/pole.png', col, row, true));
          case 'R':
            decos.add(DecoMarker('props/rickshaw.png', col, row, true));
        }
      }
    }

    if (playerStart == null) {
      throw DataLoadException('${j['id']}: no player start (P) in grid');
    }
    if (extractionCol == 0) {
      throw DataLoadException('${j['id']}: no extraction (E) in grid');
    }

    final objectives = (j['objectives'] as List)
        .map((o) {
          final m = o as Map<String, dynamic>;
          return ObjectiveDef(
            id: m['id'] as String,
            text: m['text'] as String,
            type: m['type'] as String,
            targetCol: m['targetCol'] as int?,
          );
        })
        .toList(growable: false);

    return LevelDef(
      id: j['id'] as String,
      index: j['index'] as int? ?? 1,
      displayName: j['displayName'] as String,
      area: j['area'] as String? ?? '',
      missionType: j['missionType'] as String? ?? 'escape',
      briefing: j['briefing'] as String? ?? '',
      objectives: objectives,
      music: j['music'] as String? ?? 'music/level1.wav',
      grid: grid,
      legend: (j['legend'] as Map<String, dynamic>? ?? <String, dynamic>{})
          .map((k, v) => MapEntry(k, v as String)),
      playerStart: playerStart,
      checkpoint: checkpoint,
      extractionCol: extractionCol,
      bossGateCol: j['bossGateCol'] as int? ?? 0,
      spawns: spawns,
      pickups: pickups,
      decos: decos,
      coinTotal: coinTotal,
      spawnAheadDistance:
          (j['spawnAheadDistance'] as num? ?? 960).toDouble(),
      maxActiveEnemies: j['maxActiveEnemies'] as int? ?? 14,
    );
  }
}

void _require(Map<String, dynamic> j, List<String> keys, String kind) {
  for (final k in keys) {
    if (!j.containsKey(k)) {
      throw DataLoadException('$kind definition missing required field "$k"');
    }
  }
}
