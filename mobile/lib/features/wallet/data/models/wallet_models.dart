class WalletResult {
  final bool isSuccess;
  final String? message;
  final WalletModel? wallet;
  final List<TransactionModel>? transactions;
  final int? totalCount;
  final double? cashback;

  WalletResult({
    required this.isSuccess,
    this.message,
    this.wallet,
    this.transactions,
    this.totalCount,
    this.cashback,
  });
}

class WalletModel {
  final String id;
  final double balance;
  final double totalSpent;
  final int totalCalls;
  final DateTime createdAt;
  final DateTime updatedAt;

  WalletModel({
    required this.id,
    required this.balance,
    required this.totalSpent,
    required this.totalCalls,
    required this.createdAt,
    required this.updatedAt,
  });

  factory WalletModel.fromJson(Map<String, dynamic> json) {
    return WalletModel(
      id: json['id'] ?? '',
      balance: (json['balance'] ?? 0).toDouble(),
      totalSpent: (json['totalSpent'] ?? json['total_spent'] ?? 0).toDouble(),
      totalCalls: json['totalCalls'] ?? json['total_calls'] ?? 0,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}

class TransactionModel {
  final String id;
  final String type;
  final double amount;
  final double runningBalance;
  final String? description;
  final String? referenceId;
  final DateTime createdAt;

  TransactionModel({
    required this.id,
    required this.type,
    required this.amount,
    required this.runningBalance,
    this.description,
    this.referenceId,
    required this.createdAt,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'] ?? '',
      type: json['type'] ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
      runningBalance: (json['runningBalance'] ?? json['running_balance'] ?? 0).toDouble(),
      description: json['description'],
      referenceId: json['referenceId'] ?? json['reference_id'],
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}