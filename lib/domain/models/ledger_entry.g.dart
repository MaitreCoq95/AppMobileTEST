// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ledger_entry.dart';

// **************************************************************************
// TypeAdapter
// **************************************************************************

class LedgerEntryAdapter extends TypeAdapter<LedgerEntry> {
  @override
  final int typeId = 8;

  @override
  LedgerEntry read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return LedgerEntry(
      id: fields[0] as String,
      goalId: fields[1] as String,
      type: fields[2] as LedgerEntryType,
      amount: fields[3] as double,
      date: fields[4] as DateTime,
      associationLabel: fields[5] as String?,
      checkInId: fields[6] as String?,
      description: fields[7] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, LedgerEntry obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.goalId)
      ..writeByte(2)
      ..write(obj.type)
      ..writeByte(3)
      ..write(obj.amount)
      ..writeByte(4)
      ..write(obj.date)
      ..writeByte(5)
      ..write(obj.associationLabel)
      ..writeByte(6)
      ..write(obj.checkInId)
      ..writeByte(7)
      ..write(obj.description);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LedgerEntryAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class LedgerEntryTypeAdapter extends TypeAdapter<LedgerEntryType> {
  @override
  final int typeId = 9;

  @override
  LedgerEntryType read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return LedgerEntryType.stakeDeposit;
      case 1:
        return LedgerEntryType.penalty;
      case 2:
        return LedgerEntryType.refund;
      case 3:
        return LedgerEntryType.adjustment;
      default:
        return LedgerEntryType.stakeDeposit;
    }
  }

  @override
  void write(BinaryWriter writer, LedgerEntryType obj) {
    switch (obj) {
      case LedgerEntryType.stakeDeposit:
        writer.writeByte(0);
        break;
      case LedgerEntryType.penalty:
        writer.writeByte(1);
        break;
      case LedgerEntryType.refund:
        writer.writeByte(2);
        break;
      case LedgerEntryType.adjustment:
        writer.writeByte(3);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LedgerEntryTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
