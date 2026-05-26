// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_dto.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class RecipeDtoAdapter extends TypeAdapter<RecipeDto> {
  @override
  final int typeId = 0;

  @override
  RecipeDto read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return RecipeDto()
      ..id = fields[0] as String
      ..title = fields[1] as String
      ..description = fields[2] as String
      ..categoryIndex = fields[3] as int
      ..ingredients = (fields[4] as List).cast<String>()
      ..steps = (fields[5] as List).cast<String>()
      ..isFavorite = fields[6] as bool
      ..createdAtMs = fields[7] as int;
  }

  @override
  void write(BinaryWriter writer, RecipeDto obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.categoryIndex)
      ..writeByte(4)
      ..write(obj.ingredients)
      ..writeByte(5)
      ..write(obj.steps)
      ..writeByte(6)
      ..write(obj.isFavorite)
      ..writeByte(7)
      ..write(obj.createdAtMs);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RecipeDtoAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
