// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'habit_item.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class HabitItemAdapter extends TypeAdapter<HabitItem> {
  @override
  final int typeId = 0;

  @override
  HabitItem read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return HabitItem(
      id: fields[0] as String,
      label: fields[1] as String,
      emoji: fields[2] as String?,
      category: fields[3] as String,
      isActive: fields[4] as bool,
      sortOrder: fields[5] as int,
    );
  }

  @override
  void write(BinaryWriter writer, HabitItem obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.label)
      ..writeByte(2)
      ..write(obj.emoji)
      ..writeByte(3)
      ..write(obj.category)
      ..writeByte(4)
      ..write(obj.isActive)
      ..writeByte(5)
      ..write(obj.sortOrder);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HabitItemAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
