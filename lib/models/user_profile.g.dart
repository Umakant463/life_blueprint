// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_profile.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class UserProfileAdapter extends TypeAdapter<UserProfile> {
  @override
  final int typeId = 1;

  @override
  UserProfile read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return UserProfile(
      id: fields[0] as String,
      name: fields[1] as String,
      nonNegotiables: (fields[2] as List).cast<HabitItem>(),
      brainProtection: (fields[3] as List).cast<HabitItem>(),
      moodLabels: (fields[4] as List).cast<String>(),
      roadmapPhases: (fields[5] as List).cast<RoadmapPhase>(),
      settings: (fields[6] as Map).cast<String, dynamic>(),
      dailyTaskTemplates: (fields[8] as List).cast<TaskItem>(),
      createdAt: fields[7] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, UserProfile obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.nonNegotiables)
      ..writeByte(3)
      ..write(obj.brainProtection)
      ..writeByte(4)
      ..write(obj.moodLabels)
      ..writeByte(5)
      ..write(obj.roadmapPhases)
      ..writeByte(6)
      ..write(obj.settings)
      ..writeByte(7)
      ..write(obj.createdAt)
      ..writeByte(8)
      ..write(obj.dailyTaskTemplates);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserProfileAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
