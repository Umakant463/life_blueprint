// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'milestone_item.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class MilestoneItemAdapter extends TypeAdapter<MilestoneItem> {
  @override
  final int typeId = 5;

  @override
  MilestoneItem read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return MilestoneItem(
      id: fields[0] as String,
      label: fields[1] as String,
      isCompleted: fields[2] as bool,
      completedAt: fields[3] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, MilestoneItem obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.label)
      ..writeByte(2)
      ..write(obj.isCompleted)
      ..writeByte(3)
      ..write(obj.completedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MilestoneItemAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
