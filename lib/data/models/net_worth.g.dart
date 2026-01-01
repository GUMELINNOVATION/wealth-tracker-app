// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'net_worth.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class NetWorthAdapter extends TypeAdapter<NetWorth> {
  @override
  final int typeId = 3;

  @override
  NetWorth read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return NetWorth(
      totalAssets: fields[0] as double,
      totalLiabilities: fields[1] as double,
      netWorth: fields[2] as double,
      date: fields[3] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, NetWorth obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.totalAssets)
      ..writeByte(1)
      ..write(obj.totalLiabilities)
      ..writeByte(2)
      ..write(obj.netWorth)
      ..writeByte(3)
      ..write(obj.date);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NetWorthAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
