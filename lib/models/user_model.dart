class User {
  final String id;
  final String name;
  final String email;
  final double balance;
  final int totalSpins;
  final double totalWinnings;
  final double totalWithdrawals;
  final DateTime createdAt;
  final DateTime? lastLoginAt;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.balance,
    required this.totalSpins,
    required this.totalWinnings,
    this.totalWithdrawals = 0.0,
    required this.createdAt,
    this.lastLoginAt,
  });

  User copyWith({
    String? id,
    String? name,
    String? email,
    double? balance,
    int? totalSpins,
    double? totalWinnings,
    double? totalWithdrawals,
    DateTime? createdAt,
    DateTime? lastLoginAt,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      balance: balance ?? this.balance,
      totalSpins: totalSpins ?? this.totalSpins,
      totalWinnings: totalWinnings ?? this.totalWinnings,
      totalWithdrawals: totalWithdrawals ?? this.totalWithdrawals,
      createdAt: createdAt ?? this.createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
    );
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      balance: json['balance'].toDouble(),
      totalSpins: json['total_spins'],
      totalWinnings: json['total_winnings'].toDouble(),
      totalWithdrawals: json['total_withdrawals']?.toDouble() ?? 0.0,
      createdAt: DateTime.parse(json['created_at']),
      lastLoginAt: json['last_login_at'] != null
          ? DateTime.parse(json['last_login_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'balance': balance,
      'total_spins': totalSpins,
      'total_winnings': totalWinnings,
      'total_withdrawals': totalWithdrawals,
      'created_at': createdAt.toIso8601String(),
      'last_login_at': lastLoginAt?.toIso8601String(),
    };
  }
}
