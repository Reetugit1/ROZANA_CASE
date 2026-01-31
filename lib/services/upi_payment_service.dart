import 'package:flutter/services.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';


class UPIPaymentResult {
  final String status; // success, failed, cancelled, pending
  final String? transactionId;
  final String? message;
  final String? responseCode;
  final String? approvalRef;
  final String? amount;
  final String? rawResponse;

  UPIPaymentResult({
    required this.status,
    this.transactionId,
    this.message,
    this.responseCode,
    this.approvalRef,
    this.amount,
    this.rawResponse,
  });

  bool get isSuccess => status.toLowerCase() == 'success';
  bool get isFailed => status.toLowerCase() == 'failed' || status.toLowerCase() == 'failure';
  bool get isCancelled => status.toLowerCase() == 'cancelled' || status.toLowerCase() == 'canceled';
  bool get isPending => status.toLowerCase() == 'pending' || status.toLowerCase() == 'submitted';

  factory UPIPaymentResult.fromMap(Map<dynamic, dynamic> map) {
    return UPIPaymentResult(
      status: map['status']?.toString() ?? 'unknown',
      transactionId: map['transactionId']?.toString(),
      message: map['message']?.toString(),
      responseCode: map['responseCode']?.toString(),
      approvalRef: map['approvalRef']?.toString(),
      amount: map['amount']?.toString(),
      rawResponse: map['rawResponse']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'transactionId': transactionId,
      'message': message,
      'responseCode': responseCode,
      'approvalRef': approvalRef,
      'amount': amount,
      'rawResponse': rawResponse,
    };
  }
}

class PendingTransaction {
  final String transactionId;
  final String packageName;
  final double amount;
  final int spins;
  final DateTime timestamp;

  PendingTransaction({
    required this.transactionId,
    required this.packageName,
    required this.amount,
    required this.spins,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() {
    return {
      'transactionId': transactionId,
      'packageName': packageName,
      'amount': amount,
      'spins': spins,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory PendingTransaction.fromJson(Map<String, dynamic> json) {
    return PendingTransaction(
      transactionId: json['transactionId'],
      packageName: json['packageName'],
      amount: json['amount'],
      spins: json['spins'],
      timestamp: DateTime.parse(json['timestamp']),
    );
  }
}

class UPIPaymentService {
  static const MethodChannel _channel = MethodChannel('com.rozana_cash/upi_payment');
  static const String _pendingTransactionsKey = 'pending_upi_transactions';

  static Function(UPIPaymentResult)? _paymentResultCallback;

  /// Initialize the service and set up listeners
  static Future<void> initialize() async {
    _channel.setMethodCallHandler(_handleMethodCall);
    print('✅ UPI Payment Service initialized');
  }

  /// Handle callbacks from native Android
  static Future<dynamic> _handleMethodCall(MethodCall call) async {
    if (call.method == 'onPaymentResult') {
      final result = UPIPaymentResult.fromMap(call.arguments);
      print('📲 Payment result received: ${result.status}');

      // Trigger the callback if set
      if (_paymentResultCallback != null) {
        _paymentResultCallback!(result);
      }
    }
  }

  /// Launch UPI payment with native activity result handling
  static Future<UPIPaymentResult> launchUPIPayment({
    required String upiUrl,
    required String transactionId,
    required String packageName,
    required double amount,
    required int spins,
  }) async {
    try {
      print('🚀 Launching UPI payment: $transactionId');

      // Save pending transaction locally
      await _savePendingTransaction(PendingTransaction(
        transactionId: transactionId,
        packageName: packageName,
        amount: amount,
        spins: spins,
        timestamp: DateTime.now(),
      ));

      // Call native method to launch UPI
      final result = await _channel.invokeMethod('launchUPI', {
        'url': upiUrl,
      });

      // Parse the result
      final paymentResult = UPIPaymentResult.fromMap(result);
      print('✅ Payment result: ${paymentResult.status}');

      // Remove from pending if completed
      if (paymentResult.isSuccess || paymentResult.isFailed || paymentResult.isCancelled) {
        await _removePendingTransaction(transactionId);
      }

      return paymentResult;

    } on PlatformException catch (e) {
      print('❌ Platform error: ${e.message}');
      return UPIPaymentResult(
        status: 'error',
        message: 'Failed to launch UPI: ${e.message}',
      );
    } catch (e) {
      print('❌ Error launching UPI: $e');
      return UPIPaymentResult(
        status: 'error',
        message: 'Unexpected error: $e',
      );
    }
  }

  /// Set callback for payment results (useful for app resume scenarios)
  static void setPaymentResultCallback(Function(UPIPaymentResult) callback) {
    _paymentResultCallback = callback;
  }

  /// Clear the callback
  static void clearPaymentResultCallback() {
    _paymentResultCallback = null;
  }

  /// Save pending transaction to local storage
  static Future<void> _savePendingTransaction(PendingTransaction transaction) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final transactions = await getPendingTransactions();
      transactions.add(transaction);

      final jsonList = transactions.map((t) => t.toJson()).toList();
      await prefs.setString(_pendingTransactionsKey, jsonEncode(jsonList));

      print('💾 Saved pending transaction: ${transaction.transactionId}');
    } catch (e) {
      print('❌ Error saving pending transaction: $e');
    }
  }

  /// Get all pending transactions
  static Future<List<PendingTransaction>> getPendingTransactions() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_pendingTransactionsKey);

      if (jsonString == null) return [];

      final List<dynamic> jsonList = jsonDecode(jsonString);
      return jsonList.map((json) => PendingTransaction.fromJson(json)).toList();
    } catch (e) {
      print('❌ Error getting pending transactions: $e');
      return [];
    }
  }

  /// Remove a pending transaction
  static Future<void> _removePendingTransaction(String transactionId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final transactions = await getPendingTransactions();

      transactions.removeWhere((t) => t.transactionId == transactionId);

      final jsonList = transactions.map((t) => t.toJson()).toList();
      await prefs.setString(_pendingTransactionsKey, jsonEncode(jsonList));

      print('🗑️ Removed pending transaction: $transactionId');
    } catch (e) {
      print('❌ Error removing pending transaction: $e');
    }
  }

  /// Clear all pending transactions (use with caution)
  static Future<void> clearAllPendingTransactions() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_pendingTransactionsKey);
      print('🗑️ Cleared all pending transactions');
    } catch (e) {
      print('❌ Error clearing pending transactions: $e');
    }
  }

  /// Check for stale pending transactions (older than 30 minutes)
  static Future<List<PendingTransaction>> getStalePendingTransactions() async {
    final transactions = await getPendingTransactions();
    final now = DateTime.now();

    return transactions.where((t) {
      final duration = now.difference(t.timestamp);
      return duration.inMinutes > 30;
    }).toList();
  }

  /// Simulate payment status detection (for fallback when native doesn't respond)
  static Future<UPIPaymentResult> detectPaymentStatusFallback(String transactionId) async {
    try {
      print('🔍 Fallback: Detecting payment status for: $transactionId');

      // Check if transaction exists in pending list
      final pending = await getPendingTransactions();
      final transaction = pending.firstWhere(
        (t) => t.transactionId == transactionId,
        orElse: () => throw Exception('Transaction not found'),
      );

      // In a real app, you would call your backend API here to verify the transaction
      // For now, we'll return pending status
      return UPIPaymentResult(
        status: 'pending',
        transactionId: transactionId,
        message: 'Payment is being verified. Please wait...',
        amount: transaction.amount.toString(),
      );

    } catch (e) {
      print('❌ Error in fallback detection: $e');
      return UPIPaymentResult(
        status: 'unknown',
        message: 'Unable to verify payment status',
      );
    }
  }
}

