// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'analysis_result.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AnalysisResult _$AnalysisResultFromJson(Map<String, dynamic> json) =>
    AnalysisResult(
      id: json['id'] as String,
      fileName: json['file_name'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      totalTransactions: (json['total_transactions'] as num).toInt(),
      uniqueItems: (json['unique_items'] as num).toInt(),
      rules: (json['rules'] as List<dynamic>)
          .map((e) => AssociationRule.fromJson(e as Map<String, dynamic>))
          .toList(),
      metrics: json['metrics'] as Map<String, dynamic>,
      status: json['status'] as String,
    );

Map<String, dynamic> _$AnalysisResultToJson(AnalysisResult instance) =>
    <String, dynamic>{
      'id': instance.id,
      'file_name': instance.fileName,
      'created_at': instance.createdAt.toIso8601String(),
      'total_transactions': instance.totalTransactions,
      'unique_items': instance.uniqueItems,
      'rules': instance.rules,
      'metrics': instance.metrics,
      'status': instance.status,
    };
