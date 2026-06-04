import 'package:json_annotation/json_annotation.dart';

part 'transaction.g.dart';

@JsonSerializable()
class Transaction {
  final String id;
  final String customerId;
  final List<String> items;
  final DateTime timestamp;
  final double totalAmount;

  Transaction({
    required this.id,
    required this.customerId,
    required this.items,
    required this.timestamp,
    required this.totalAmount,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) => _$TransactionFromJson(json);
  Map<String, dynamic> toJson() => _$TransactionToJson(this);
}
