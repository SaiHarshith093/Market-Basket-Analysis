// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transaction.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Transaction _$TransactionFromJson(Map<String, dynamic> json) => Transaction(
  id: json['id'] as String,
  customerId: json['customerId'] as String,
  items: (json['items'] as List<dynamic>).map((e) => e as String).toList(),
  timestamp: DateTime.parse(json['timestamp'] as String),
  totalAmount: (json['totalAmount'] as num).toDouble(),
);

Map<String, dynamic> _$TransactionToJson(Transaction instance) =>
    <String, dynamic>{
      'id': instance.id,
      'customerId': instance.customerId,
      'items': instance.items,
      'timestamp': instance.timestamp.toIso8601String(),
      'totalAmount': instance.totalAmount,
    };
