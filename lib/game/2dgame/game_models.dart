import 'dart:math' as math;

/// Enum for different object types in the game world
enum ObjType { tree, bush, stone, litter, bird, npc }

/// Represents a world object (interactive or environmental)
class WorldObject {
  final math.Point<double> position;
  final String asset;
  final double size;
  final ObjType type;
  final int? spriteType;
  final int? dbIndex; // Reference to database index for birds and litter
  bool isActive;

  WorldObject({
    required this.position,
    required this.asset,
    required this.size,
    required this.type,
    this.spriteType,
    this.dbIndex,
    this.isActive = true,
  });
}

/// Represents a floor patch with different texture/appearance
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
