// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'association_rule.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AssociationRule _$AssociationRuleFromJson(Map<String, dynamic> json) =>
    AssociationRule(
      antecedents: (json['antecedents'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      consequents: (json['consequents'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      support: (json['support'] as num).toDouble(),
      confidence: (json['confidence'] as num).toDouble(),
      lift: (json['lift'] as num).toDouble(),
      description: json['description'] as String,
    );

Map<String, dynamic> _$AssociationRuleToJson(AssociationRule instance) =>
    <String, dynamic>{
      'antecedents': instance.antecedents,
      'consequents': instance.consequents,
      'support': instance.support,
      'confidence': instance.confidence,
      'lift': instance.lift,
      'description': instance.description,
    };
