// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'check_in.dart';

// **************************************************************************
// TypeAdapter
// **************************************************************************

class CheckInAdapter extends TypeAdapter<CheckIn> {
  @override
  final int typeId = 6;

  @override
  CheckIn read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CheckIn(
      id: fields[0] as String,
      goalId: fields[1] as String,
      date: fields[2] as DateTime,
      status: fields[3] as CheckInStatus,
      createdAt: fields[4] as DateTime,
      validatedAt: fields[5] as DateTime?,
      validatedBy: fields[6] as String?,
      note: fields[7] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, CheckIn obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.goalId)
      ..writeByte(2)
      ..write(obj.date)
      ..writeByte(3)
      ..write(obj.status)
      ..writeByte(4)
      ..write(obj.createdAt)
      ..writeByte(5)
      ..write(obj.validatedAt)
      ..writeByte(6)
      ..write(obj.validatedBy)
      ..writeByte(7)
      ..write(obj.note);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CheckInAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class CheckInStatusAdapter extends TypeAdapter<CheckInStatus> {
  @override
  final int typeId = 7;

  @override
  CheckInStatus read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return CheckInStatus.pending;
      case 1:
        return CheckInStatus.success;
      case 2:
        return CheckInStatus.failed;
      case 3:
        return CheckInStatus.missed;
      default:
        return CheckInStatus.pending;
    }
  }

  @override
  void write(BinaryWriter writer, CheckInStatus obj) {
    switch (obj) {
      case CheckInStatus.pending:
        writer.writeByte(0);
        break;
      case CheckInStatus.success:
        writer.writeByte(1);
        break;
      case CheckInStatus.failed:
        writer.writeByte(2);
        break;
      case CheckInStatus.missed:
        writer.writeByte(3);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CheckInStatusAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
