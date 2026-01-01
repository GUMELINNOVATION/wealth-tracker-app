// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'income_summary.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class IncomeSummaryAdapter extends TypeAdapter<IncomeSummary> {
  @override
  final int typeId = 1;

  @override
  IncomeSummary read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return IncomeSummary(
      totalIncome: fields[0] as double,
      primaryIncome: fields[1] as double,
      sideIncome: fields[2] as double,
      date: fields[3] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, IncomeSummary obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.totalIncome)
      ..writeByte(1)
      ..write(obj.primaryIncome)
      ..writeByte(2)
      ..write(obj.sideIncome)
      ..writeByte(3)
      ..write(obj.date);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is IncomeSummaryAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
