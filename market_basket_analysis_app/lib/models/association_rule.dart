import 'package:json_annotation/json_annotation.dart';

part 'association_rule.g.dart';

@JsonSerializable()
class AssociationRule {
  final List<String> antecedents;
  final List<String> consequents;
  final double support;
  final double confidence;
  final double lift;
  final String description;

  AssociationRule({
    required this.antecedents,
    required this.consequents,
    required this.support,
    required this.confidence,
    required this.lift,
    required this.description,
  });

  factory AssociationRule.fromJson(Map<String, dynamic> json) => _$AssociationRuleFromJson(json);
  Map<String, dynamic> toJson() => _$AssociationRuleToJson(this);
}
