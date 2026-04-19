// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'diagnosis_record.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class DiagnosisRecordAdapter extends TypeAdapter<DiagnosisRecord> {
  @override
  final int typeId = 0;

  @override
  DiagnosisRecord read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DiagnosisRecord(
      id: fields[0] as String,
      diseaseId: fields[1] as String,
      diseaseName: fields[2] as String,
      severity: fields[3] as String,
      confidence: fields[4] as double,
      imagePath: fields[5] as String,
      timestamp: fields[6] as DateTime,
      cropType: fields[7] as String,
      treatmentGiven: fields[8] as String,
      languageCode: fields[9] as String,
    );
  }

  @override
  void write(BinaryWriter writer, DiagnosisRecord obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.diseaseId)
      ..writeByte(2)
      ..write(obj.diseaseName)
      ..writeByte(3)
      ..write(obj.severity)
      ..writeByte(4)
      ..write(obj.confidence)
      ..writeByte(5)
      ..write(obj.imagePath)
      ..writeByte(6)
      ..write(obj.timestamp)
      ..writeByte(7)
      ..write(obj.cropType)
      ..writeByte(8)
      ..write(obj.treatmentGiven)
      ..writeByte(9)
      ..write(obj.languageCode);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DiagnosisRecordAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
