import 'package:json_annotation/json_annotation.dart';
import 'association_rule.dart';

part 'analysis_result.g.dart';

@JsonSerializable()
class AnalysisResult {
  final String id;
  @JsonKey(name: 'file_name')
  final String fileName;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'total_transactions')
  final int totalTransactions;
  @JsonKey(name: 'unique_items')
  final int uniqueItems;
  final List<AssociationRule> rules;
  final Map<String, dynamic> metrics;
  final String status;

  AnalysisResult({
    required this.id,
    required this.fileName,
    required this.createdAt,
    required this.totalTransactions,
    required this.uniqueItems,
    required this.rules,
    required this.metrics,
    required this.status,
  });

  factory AnalysisResult.fromJson(Map<String, dynamic> json) => _$AnalysisResultFromJson(json);
  Map<String, dynamic> toJson() => _$AnalysisResultToJson(this);
}
