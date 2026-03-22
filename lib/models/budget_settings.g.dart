// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'budget_settings.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class BudgetSettingsAdapter extends TypeAdapter<BudgetSettings> {
  @override
  final int typeId = 7;

  @override
  BudgetSettings read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return BudgetSettings(
      dailyBudget: fields[0] as double,
      currency: fields[1] as String,
      categories: (fields[2] as List).cast<String>(),
    );
  }

  @override
  void write(BinaryWriter writer, BudgetSettings obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.dailyBudget)
      ..writeByte(1)
      ..write(obj.currency)
      ..writeByte(2)
      ..write(obj.categories);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BudgetSettingsAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
