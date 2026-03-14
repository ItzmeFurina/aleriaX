import 'dart:math' as math;

enum ObjType { tree, bush, stone, litter, bird }

class WorldObject {
  final math.Point<double> position;
  final String asset;
  final double size;
  final ObjType type;
  final int? spriteType;
  bool isActive;
  final int? dbIndex;

  WorldObject({
    required this.position,
    required this.asset,
    required this.size,
    required this.type,
    this.spriteType,
    this.isActive = true,
    this.dbIndex,
  });
}

class FloorPatch {
  final math.Point<double> position;
  final double width;
  final double height;

  FloorPatch({
    required this.position,
    required this.width,
    required this.height,
  });
}