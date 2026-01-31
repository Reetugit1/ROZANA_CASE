class SpinResult {
  final String id;
  final String userId;
  final double winningAmount;
  final String prizeType;
  final String prizeId; // Added this field to fix the error
  final DateTime spunAt;
  final Map<String, dynamic>? metadata;

  SpinResult({
    required this.id,
    required this.userId,
    required this.winningAmount,
    required this.prizeType,
    required this.prizeId, // Added required parameter
    required this.spunAt,
    this.metadata,
  });

  factory SpinResult.fromJson(Map<String, dynamic> json) {
    return SpinResult(
      id: json['id'],
      userId: json['user_id'],
      winningAmount: json['winning_amount'].toDouble(),
      prizeType: json['prize_type'],
      prizeId: json['prize_id'] ?? '', // Added field
      spunAt: DateTime.parse(json['spun_at']),
      metadata: json['metadata'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'winning_amount': winningAmount,
      'prize_type': prizeType,
      'prize_id': prizeId, // Added field
      'spun_at': spunAt.toIso8601String(),
      'metadata': metadata,
    };
  }
}

class WheelPrize {
  final String id;
  final String name;
  final double amount;
  final String color;
  final double probability;
  final String icon;
  final bool isActive;

  WheelPrize({
    required this.id,
    required this.name,
    required this.amount,
    required this.color,
    required this.probability,
    required this.icon,
    required this.isActive,
  });

  factory WheelPrize.fromJson(Map<String, dynamic> json) {
    return WheelPrize(
      id: json['id'],
      name: json['name'],
      amount: json['amount'].toDouble(),
      color: json['color'],
      probability: json['probability'].toDouble(),
      icon: json['icon'],
      isActive: json['is_active'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'amount': amount,
      'color': color,
      'probability': probability,
      'icon': icon,
      'is_active': isActive,
    };
  }
}

// RechargePackage class removed - it's already defined in transaction_model.dart
