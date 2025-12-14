// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'goal.dart';

// **************************************************************************
// TypeAdapter
// **************************************************************************

class GoalAdapter extends TypeAdapter<Goal> {
  @override
  final int typeId = 2;

  @override
  Goal read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Goal(
      id: fields[0] as String,
      title: fields[1] as String,
      frequency: fields[2] as GoalFrequency,
      weekDays: (fields[3] as List?)?.cast<int>(),
      startDate: fields[4] as DateTime,
      endDate: fields[5] as DateTime,
      hasStake: fields[6] as bool,
      stakeAmount: fields[7] as double,
      hasPenalty: fields[8] as bool,
      penaltyAmount: fields[9] as double,
      associationLabel: fields[10] as String?,
      validationType: fields[11] as ValidationType,
      buddyId: fields[12] as String?,
      status: fields[13] as GoalStatus,
      createdAt: fields[14] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, Goal obj) {
    writer
      ..writeByte(15)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.frequency)
      ..writeByte(3)
      ..write(obj.weekDays)
      ..writeByte(4)
      ..write(obj.startDate)
      ..writeByte(5)
      ..write(obj.endDate)
      ..writeByte(6)
      ..write(obj.hasStake)
      ..writeByte(7)
      ..write(obj.stakeAmount)
      ..writeByte(8)
      ..write(obj.hasPenalty)
      ..writeByte(9)
      ..write(obj.penaltyAmount)
      ..writeByte(10)
      ..write(obj.associationLabel)
      ..writeByte(11)
      ..write(obj.validationType)
      ..writeByte(12)
      ..write(obj.buddyId)
      ..writeByte(13)
      ..write(obj.status)
      ..writeByte(14)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GoalAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class GoalFrequencyAdapter extends TypeAdapter<GoalFrequency> {
  @override
  final int typeId = 3;

  @override
  GoalFrequency read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return GoalFrequency.daily;
      case 1:
        return GoalFrequency.weekly;
      default:
        return GoalFrequency.daily;
    }
  }

  @override
  void write(BinaryWriter writer, GoalFrequency obj) {
    switch (obj) {
      case GoalFrequency.daily:
        writer.writeByte(0);
        break;
      case GoalFrequency.weekly:
        writer.writeByte(1);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GoalFrequencyAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class ValidationTypeAdapter extends TypeAdapter<ValidationType> {
  @override
  final int typeId = 4;

  @override
  ValidationType read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return ValidationType.solo;
      case 1:
        return ValidationType.buddy;
      default:
        return ValidationType.solo;
    }
  }

  @override
  void write(BinaryWriter writer, ValidationType obj) {
    switch (obj) {
      case ValidationType.solo:
        writer.writeByte(0);
        break;
      case ValidationType.buddy:
        writer.writeByte(1);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ValidationTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class GoalStatusAdapter extends TypeAdapter<GoalStatus> {
  @override
  final int typeId = 5;

  @override
  GoalStatus read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return GoalStatus.active;
      case 1:
        return GoalStatus.completed;
      case 2:
        return GoalStatus.failed;
      case 3:
        return GoalStatus.archived;
      default:
        return GoalStatus.active;
    }
  }

  @override
  void write(BinaryWriter writer, GoalStatus obj) {
    switch (obj) {
      case GoalStatus.active:
        writer.writeByte(0);
        break;
      case GoalStatus.completed:
        writer.writeByte(1);
        break;
      case GoalStatus.failed:
        writer.writeByte(2);
        break;
      case GoalStatus.archived:
        writer.writeByte(3);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GoalStatusAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
