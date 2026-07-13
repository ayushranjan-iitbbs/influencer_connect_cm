import 'package:cloud_firestore/cloud_firestore.dart';

class WalletTransaction {
  final String id;
  final String title;
  final int amount;
  final String status; // successful | on_hold
  final DateTime date;
  WalletTransaction({
    required this.id,
    required this.title,
    required this.amount,
    required this.status,
    required this.date,
  });
  factory WalletTransaction.fromMap(String id, Map<String, dynamic> m) =>
      WalletTransaction(
        id: id,
        title: m['title'] ?? '',
        amount: (m['amount'] ?? 0) as int,
        status: m['status'] ?? 'successful',
        date: (m['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      );
}
