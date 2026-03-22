// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'roadmap_phase.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class RoadmapPhaseAdapter extends TypeAdapter<RoadmapPhase> {
  @override
  final int typeId = 4;

  @override
  RoadmapPhase read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return RoadmapPhase(
      id: fields[0] as String,
      title: fields[1] as String,
      duration: fields[2] as String,
      goal: fields[3] as String,
      actions: (fields[4] as List).cast<String>(),
      milestones: (fields[5] as List).cast<MilestoneItem>(),
      colorKey: fields[6] as String,
      sortOrder: fields[7] as int,
    );
  }

  @override
  void write(BinaryWriter writer, RoadmapPhase obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.duration)
      ..writeByte(3)
      ..write(obj.goal)
      ..writeByte(4)
      ..write(obj.actions)
      ..writeByte(5)
      ..write(obj.milestones)
      ..writeByte(6)
      ..write(obj.colorKey)
      ..writeByte(7)
      ..write(obj.sortOrder);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RoadmapPhaseAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
