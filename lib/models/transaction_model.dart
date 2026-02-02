class Transaction {
  final String id;
  final String userId;
  final TransactionType type;
  final double amount;
  final String description;
  final TransactionStatus status;
  final DateTime createdAt;
  final Map<String, dynamic>? metadata;

  Transaction({
    required this.id,
    required this.userId,
    required this.type,
    required this.amount,
    required this.description,
    required this.status,
    required this.createdAt,
    this.metadata,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'],
      userId: json['user_id'],
      type: TransactionType.values.firstWhere(
        (e) => e.toString().split('.').last == json['type'],
      ),
      amount: json['amount'].toDouble(),
      description: json['description'],
      status: TransactionStatus.values.firstWhere(
        (e) => e.toString().split('.').last == json['status'],
      ),
      createdAt: DateTime.parse(json['created_at']),
      metadata: json['metadata'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'type': type.toString().split('.').last,
      'amount': amount,
      'description': description,
      'status': status.toString().split('.').last,
      'created_at': createdAt.toIso8601String(),
      'metadata': metadata,
    };
  }
}

enum TransactionType {
  recharge,
  win,
  loss,
  spin,
  withdrawal, // Added withdrawal type
}

enum TransactionStatus { pending, completed, failed }

class RechargePackage {
  final String id;
  final String name;
 // final String packId;
  final double amount;
  final int spins;
  final String description;
  final bool isActive;

  RechargePackage({
    required this.id,
    required this.name,
  //  required this.packId,
    required this.amount,
    required this.spins,
    required this.description,
    this.isActive = true,
  });
}

// New withdrawal request model
class WithdrawalRequest {
  final String id;
  final String userId;
  final double amount;
  final WithdrawalMethod method;
  final WithdrawalStatus status;
  final DateTime requestedAt;
  final DateTime? processedAt;
  final String? transactionId;
  final String? remarks;

  // UPI details
  final String? upiId;
  final String? upiName;

  // Bank details
  final String? accountNumber;
  final String? accountHolderName;
  final String? ifscCode;
  final String? bankName;

  WithdrawalRequest({
    required this.id,
    required this.userId,
    required this.amount,
    required this.method,
    required this.status,
    required this.requestedAt,
    this.processedAt,
    this.transactionId,
    this.remarks,
    this.upiId,
    this.upiName,
    this.accountNumber,
    this.accountHolderName,
    this.ifscCode,
    this.bankName,
  });

  WithdrawalRequest copyWith({
    String? id,
    String? userId,
    double? amount,
    WithdrawalMethod? method,
    WithdrawalStatus? status,
    DateTime? requestedAt,
    DateTime? processedAt,
    String? transactionId,
    String? remarks,
    String? upiId,
    String? upiName,
    String? accountNumber,
    String? accountHolderName,
    String? ifscCode,
    String? bankName,
  }) {
    return WithdrawalRequest(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      amount: amount ?? this.amount,
      method: method ?? this.method,
      status: status ?? this.status,
      requestedAt: requestedAt ?? this.requestedAt,
      processedAt: processedAt ?? this.processedAt,
      transactionId: transactionId ?? this.transactionId,
      remarks: remarks ?? this.remarks,
      upiId: upiId ?? this.upiId,
      upiName: upiName ?? this.upiName,
      accountNumber: accountNumber ?? this.accountNumber,
      accountHolderName: accountHolderName ?? this.accountHolderName,
      ifscCode: ifscCode ?? this.ifscCode,
      bankName: bankName ?? this.bankName,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'amount': amount,
      'method': method.toString().split('.').last,
      'status': status.toString().split('.').last,
      'requestedAt': requestedAt.toIso8601String(),
      'processedAt': processedAt?.toIso8601String(),
      'transactionId': transactionId,
      'remarks': remarks,
      'upiId': upiId,
      'upiName': upiName,
      'accountNumber': accountNumber,
      'accountHolderName': accountHolderName,
      'ifscCode': ifscCode,
      'bankName': bankName,
    };
  }

  factory WithdrawalRequest.fromJson(Map<String, dynamic> json) {
    return WithdrawalRequest(
      id: json['id'],
      userId: json['userId'],
      amount: json['amount'].toDouble(),
      method: WithdrawalMethod.values.firstWhere(
        (e) => e.toString().split('.').last == json['method'],
      ),
      status: WithdrawalStatus.values.firstWhere(
        (e) => e.toString().split('.').last == json['status'],
      ),
      requestedAt: DateTime.parse(json['requestedAt']),
      processedAt: json['processedAt'] != null
          ? DateTime.parse(json['processedAt'])
          : null,
      transactionId: json['transactionId'],
      remarks: json['remarks'],
      upiId: json['upiId'],
      upiName: json['upiName'],
      accountNumber: json['accountNumber'],
      accountHolderName: json['accountHolderName'],
      ifscCode: json['ifscCode'],
      bankName: json['bankName'],
    );
  }
}

enum WithdrawalMethod { upi, bank }

enum WithdrawalStatus { pending, processing, completed, failed, cancelled }
