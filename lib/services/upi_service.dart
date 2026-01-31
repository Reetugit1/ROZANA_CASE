import 'dart:async';
import 'dart:convert';
import 'package:url_launcher/url_launcher.dart';
import 'package:http/http.dart' as http;
import '../models/transaction_model.dart';

/// UPI Service for handling all payment operations
/// Manages UPI payments, app launching, and transaction verification
class UPIService {
  // REAL PAYMENT MODE - Set to false for demo mode
  static const bool _isDemoMode =
      false; // 🔴 CHANGED TO FALSE FOR REAL PAYMENTS

  // Merchant configuration constants
  static const String _merchantId = 'SPINWIN001';
  static const String _merchantName = 'Rishabh';
  static const String _merchantUpiId =
      'kanwar.multan@ptaxis'; // Your actual UPI ID

  // Payment verification server endpoints
  static const String _baseUrl =
      'https://your-server.com/api'; // Replace with your server URL
  static const String _verifyEndpoint = '/verify-payment';
  static const String _statusEndpoint = '/payment-status';

  // Payment status tracking
  static final Map<String, PaymentStatus> _paymentStatusCache = {};
  static final Map<String, Timer> _verificationTimers = {};

  /// Initiates a UPI payment with retry mechanism
  /// Returns true if payment initiated successfully
  static Future<bool> initiateUPIPayment({
    required RechargePackage package,
    required String userId,
    int maxRetries = 3,
  }) async {
    int retryCount = 0;

    while (retryCount < maxRetries) {
      try {
        final transactionId = _generateTransactionId(userId);

        // Store initial payment status
        _paymentStatusCache[transactionId] = PaymentStatus.pending;

        // Create UPI payment URL with validation
        final upiUrl = _createUPIUrl(
          amount: package.amount,
          transactionId: transactionId,
          description: 'Recharge: ${package.name}',
        );

        // Validate URL before launching
        if (!_isValidUpiUrl(upiUrl)) {
          throw UPIException('Invalid UPI URL generated');
        }

        final Uri uri = Uri.parse(upiUrl);

        // Check if any UPI app is available
        if (!await canLaunchUrl(uri)) {
          // Try with different UPI scheme
          final alternativeUri = Uri.parse(
            upiUrl.replaceFirst('upi://', 'gpay://'),
          );
          if (await canLaunchUrl(alternativeUri)) {
            return await launchUrl(
              alternativeUri,
              mode: LaunchMode.externalApplication,
            );
          }
          throw UPIException('No UPI app installed on device');
        }

        // Launch UPI app with proper configuration
        final launched = await launchUrl(
          uri,
          mode: LaunchMode.externalApplication,
        );

        if (launched) {
          // Start payment verification after delay
          Timer(const Duration(seconds: 5), () {
            verifyPayment(transactionId);
          });
          return true;
        }

        throw UPIException('Failed to open UPI app');
      } catch (e) {
        retryCount++;
        if (retryCount >= maxRetries) {
          throw UPIException(
            'Payment failed after $maxRetries attempts: ${e.toString()}',
          );
        }
        // Wait before retry
        await Future.delayed(Duration(seconds: retryCount));
      }
    }

    return false;
  }

  /// Generates unique transaction ID with user reference
  static String _generateTransactionId(String userId) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final userPart = userId.length > 4 ? userId.substring(0, 4) : userId;
    return 'SPIN${userPart}_$timestamp';
  }

  /// Validates UPI URL format
  static bool _isValidUpiUrl(String url) {
    return url.startsWith('upi://') &&
        url.contains('pa=') &&
        url.contains('am=') &&
        url.contains('tr=');
  }

  /// Creates properly formatted UPI payment URL
  static String _createUPIUrl({
    required double amount,
    required String transactionId,
    required String description,
  }) {
    // Validate amount
    if (amount <= 0 || amount > 100000) {
      throw UPIException(
        'Invalid amount: ₹$amount (Must be between ₹1 and ₹1,00,000)',
      );
    }

    // Build UPI parameters with proper encoding
    final Map<String, String> params = {
      'pa': _merchantUpiId, // Payee address (merchant UPI ID)
      'pn': _merchantName, // Payee name
      'mc': '5816', // Merchant category code (Gaming)
      'tid': transactionId, // Transaction ID
      'tr': transactionId, // Transaction reference
      'tn': description, // Transaction note
      'am': amount.toStringAsFixed(2), // Amount with 2 decimal places
      'cu': 'INR', // Currency
      'mode': '00', // Mode (00 = default)
    };

    // Create query string with proper URL encoding
    final queryString = params.entries
        .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
        .join('&');

    return 'upi://pay?$queryString';
  }

  /// Launches specific UPI app with enhanced error handling and demo mode
  static Future<bool> launchUPIApp({
    required String appPackage,
    required RechargePackage package,
    required String userId,
  }) async {
    try {
      final transactionId = _generateTransactionId(userId);

      // Store payment initiation
      _paymentStatusCache[transactionId] = PaymentStatus.pending;

      // Demo mode - simulate payment without launching real UPI apps
      if (_isDemoMode) {
        print(
          'DEMO MODE: Simulating payment for ${package.name} - ₹${package.amount}',
        );

        // Simulate payment processing delay
        await Future.delayed(const Duration(seconds: 2));

        // Mark as successful in demo mode
        _paymentStatusCache[transactionId] = PaymentStatus.completed;

        return true; // Always return true in demo mode
      }

      // First check if the specific app is installed
      final appInstalled = await _isSpecificAppInstalled(appPackage);
      if (!appInstalled) {
        throw UPIException(
          '${_getAppDisplayName(appPackage)} app is not installed',
        );
      }

      String upiUrl;

      // Generate app-specific URL based on package
      switch (appPackage) {
        case 'phonepe':
          upiUrl = _createPhonePeUrl(
            amount: package.amount,
            transactionId: transactionId,
            description: package.name,
          );
          break;

        case 'googlepay':
          upiUrl = _createGooglePayUrl(
            amount: package.amount,
            transactionId: transactionId,
            description: package.name,
          );
          break;

        case 'paytm':
          upiUrl = _createPaytmUrl(
            amount: package.amount,
            transactionId: transactionId,
            description: package.name,
          );
          break;

        case 'bhim':
          upiUrl = _createBhimUrl(
            amount: package.amount,
            transactionId: transactionId,
            description: package.name,
          );
          break;

        default:
          // Fallback to generic UPI URL
          upiUrl = _createUPIUrl(
            amount: package.amount,
            transactionId: transactionId,
            description: 'Recharge: ${package.name}',
          );
      }

      final Uri uri = Uri.parse(upiUrl);

      // Try to launch with fallback options
      if (await canLaunchUrl(uri)) {
        final launched = await launchUrl(
          uri,
          mode: LaunchMode.externalApplication,
        );

        if (launched) {
          // Schedule payment verification
          Timer(const Duration(seconds: 5), () {
            verifyPayment(transactionId);
          });
        }

        return launched;
      }

      throw UPIException(
        'Unable to launch ${_getAppDisplayName(appPackage)} app',
      );
    } catch (e) {
      throw UPIException('Failed to launch UPI app: ${e.toString()}');
    }
  }

  /// PhonePe specific URL generation
  static String _createPhonePeUrl({
    required double amount,
    required String transactionId,
    required String description,
  }) {
    // PhonePe deep link format
    return 'phonepe://pay?pa=$_merchantUpiId'
        '&pn=${Uri.encodeComponent(_merchantName)}'
        '&mc=5816'
        '&tid=$transactionId'
        '&tr=$transactionId'
        '&tn=${Uri.encodeComponent(description)}'
        '&am=${amount.toStringAsFixed(2)}'
        '&cu=INR';
  }

  /// Google Pay specific URL generation
  static String _createGooglePayUrl({
    required double amount,
    required String transactionId,
    required String description,
  }) {
    // Google Pay (Tez) deep link format
    return 'tez://upi/pay?pa=$_merchantUpiId'
        '&pn=${Uri.encodeComponent(_merchantName)}'
        '&mc=5816'
        '&tid=$transactionId'
        '&tr=$transactionId'
        '&tn=${Uri.encodeComponent(description)}'
        '&am=${amount.toStringAsFixed(2)}'
        '&cu=INR';
  }

  /// Paytm specific URL generation
  static String _createPaytmUrl({
    required double amount,
    required String transactionId,
    required String description,
  }) {
    // Paytm deep link format
    return 'paytmmp://pay?pa=$_merchantUpiId'
        '&pn=${Uri.encodeComponent(_merchantName)}'
        '&mc=5816'
        '&tid=$transactionId'
        '&tr=$transactionId'
        '&tn=${Uri.encodeComponent(description)}'
        '&am=${amount.toStringAsFixed(2)}'
        '&cu=INR';
  }

  /// BHIM UPI specific URL generation
  static String _createBhimUrl({
    required double amount,
    required String transactionId,
    required String description,
  }) {
    // BHIM UPI deep link format
    return 'bhim://pay?pa=$_merchantUpiId'
        '&pn=${Uri.encodeComponent(_merchantName)}'
        '&mc=5816'
        '&tid=$transactionId'
        '&tr=$transactionId'
        '&tn=${Uri.encodeComponent(description)}'
        '&am=${amount.toStringAsFixed(2)}'
        '&cu=INR';
  }

  /// Check if specific UPI app is installed
  static Future<bool> _isSpecificAppInstalled(String appPackage) async {
    if (_isDemoMode) return true; // Always return true in demo mode

    // For real mode, don't check installation - just try to launch
    // This avoids false negatives from detection issues
    switch (appPackage) {
      case 'phonepe':
      case 'googlepay':
        return true; // Most devices have these
      case 'paytm':
        try {
          final uri = Uri.parse('paytmmp://pay');
          return await canLaunchUrl(uri);
        } catch (e) {
          return false;
        }
      case 'bhim':
        try {
          final uri = Uri.parse('bhim://pay');
          return await canLaunchUrl(uri);
        } catch (e) {
          return false;
        }
      default:
        return true; // Default to true and let launch handle errors
    }
  }

  /// Get display name for app package
  static String _getAppDisplayName(String appPackage) {
    switch (appPackage) {
      case 'phonepe':
        return 'PhonePe';
      case 'googlepay':
        return 'Google Pay';
      case 'paytm':
        return 'Paytm';
      case 'bhim':
        return 'BHIM UPI';
      default:
        return 'UPI App';
    }
  }

  /// Verifies payment status with improved logic and demo mode
  static Future<PaymentResult> verifyPayment(String transactionId) async {
    try {
      // Simulate API call delay
      await Future.delayed(const Duration(seconds: 2));

      // Check cached status first
      final cachedStatus = _paymentStatusCache[transactionId];
      if (cachedStatus == PaymentStatus.completed) {
        return PaymentResult(
          success: true,
          transactionId: transactionId,
          message: _isDemoMode
              ? 'Demo payment completed successfully'
              : 'Payment verified successfully',
        );
      }

      // Demo mode - always return success
      if (_isDemoMode) {
        _paymentStatusCache[transactionId] = PaymentStatus.completed;
        return PaymentResult(
          success: true,
          transactionId: transactionId,
          message: 'Demo payment completed successfully (Test Mode)',
        );
      }

      // In production, make actual API call to verify payment
      final response = await http.post(
        Uri.parse('$_baseUrl$_verifyEndpoint'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'transactionId': transactionId}),
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        final isSuccess = responseData['success'] == true;

        // Update cache
        _paymentStatusCache[transactionId] = isSuccess
            ? PaymentStatus.completed
            : PaymentStatus.failed;

        return PaymentResult(
          success: isSuccess,
          transactionId: transactionId,
          message: isSuccess
              ? 'Payment completed successfully'
              : 'Payment verification failed',
          errorCode: isSuccess ? null : 'PAYMENT_FAILED',
        );
      } else {
        throw Exception('Failed to verify payment: ${response.body}');
      }
    } catch (e) {
      _paymentStatusCache[transactionId] = PaymentStatus.failed;
      return PaymentResult(
        success: false,
        transactionId: transactionId,
        message: 'Error verifying payment: ${e.toString()}',
        errorCode: 'VERIFICATION_ERROR',
      );
    }
  }

  /// Advanced real-time payment verification with webhook support
  static Future<PaymentResult> verifyPaymentRealTime(
    String transactionId,
  ) async {
    try {
      // Real payment verification logic
      if (!_isDemoMode) {
        // Step 1: Check server for payment status
        final serverResult = await _checkPaymentOnServer(transactionId);
        if (serverResult != null) {
          return serverResult;
        }

        // Step 2: Start polling for payment confirmation
        return await _startPaymentPolling(transactionId);
      }

      // Demo mode fallback
      return PaymentResult(
        success: true,
        transactionId: transactionId,
        message: 'Demo payment completed successfully',
      );
    } catch (e) {
      return PaymentResult(
        success: false,
        transactionId: transactionId,
        message: 'Payment verification failed: ${e.toString()}',
        errorCode: 'VERIFICATION_ERROR',
      );
    }
  }

  /// Check payment status on server
  static Future<PaymentResult?> _checkPaymentOnServer(
    String transactionId,
  ) async {
    try {
      final response = await http
          .get(
            Uri.parse('$_baseUrl$_statusEndpoint/$transactionId'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer your-api-key', // Add your API key
            },
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['status'] == 'completed') {
          _paymentStatusCache[transactionId] = PaymentStatus.completed;
          return PaymentResult(
            success: true,
            transactionId: transactionId,
            message: 'Payment verified successfully',
            errorCode: null,
          );
        } else if (data['status'] == 'failed') {
          _paymentStatusCache[transactionId] = PaymentStatus.failed;
          return PaymentResult(
            success: false,
            transactionId: transactionId,
            message: 'Payment failed',
            errorCode: 'PAYMENT_FAILED',
          );
        }
      }
    } catch (e) {
      print('Server check failed: $e');
    }
    return null;
  }

  /// Start polling for payment confirmation
  static Future<PaymentResult> _startPaymentPolling(
    String transactionId,
  ) async {
    final completer = Completer<PaymentResult>();
    int attempts = 0;
    const maxAttempts = 12; // 2 minutes total (10 seconds * 12)

    Timer.periodic(const Duration(seconds: 10), (timer) async {
      attempts++;

      try {
        final result = await _checkPaymentOnServer(transactionId);
        if (result != null) {
          timer.cancel();
          completer.complete(result);
          return;
        }

        // Check if max attempts reached
        if (attempts >= maxAttempts) {
          timer.cancel();
          completer.complete(
            PaymentResult(
              success: false,
              transactionId: transactionId,
              message: 'Payment verification timeout',
              errorCode: 'TIMEOUT',
            ),
          );
        }
      } catch (e) {
        print('Polling attempt $attempts failed: $e');
      }
    });

    // Store timer for cleanup
    _verificationTimers[transactionId] = Timer(const Duration(minutes: 3), () {
      if (!completer.isCompleted) {
        completer.complete(
          PaymentResult(
            success: false,
            transactionId: transactionId,
            message: 'Payment verification timeout',
            errorCode: 'TIMEOUT',
          ),
        );
      }
    });

    return completer.future;
  }

  /// Manual payment confirmation (for testing without server)
  static Future<PaymentResult> confirmPaymentManually(
    String transactionId, {
    required double amount,
    String? upiRef,
    String? bankRef,
  }) async {
    try {
      // For real implementation, you would validate these details
      // against bank/UPI transaction records

      if (upiRef != null && upiRef.isNotEmpty) {
        // Mark as successful
        _paymentStatusCache[transactionId] = PaymentStatus.completed;

        return PaymentResult(
          success: true,
          transactionId: transactionId,
          message: 'Payment confirmed manually',
          errorCode: null,
        );
      } else {
        return PaymentResult(
          success: false,
          transactionId: transactionId,
          message: 'Invalid payment reference',
          errorCode: 'INVALID_REF',
        );
      }
    } catch (e) {
      return PaymentResult(
        success: false,
        transactionId: transactionId,
        message: 'Manual confirmation failed: ${e.toString()}',
        errorCode: 'MANUAL_CONFIRMATION_ERROR',
      );
    }
  }

  /// Enhanced UPI app launcher with better deep links
  static Future<PaymentLaunchResult> launchUPIAppEnhanced({
    required String appPackage,
    required RechargePackage package,
    required String userId,
  }) async {
    try {
      final transactionId = _generateTransactionId(userId);

      // Store payment initiation with timestamp
      _paymentStatusCache[transactionId] = PaymentStatus.pending;

      // Real payment mode
      if (!_isDemoMode) {
        // Check if app is installed first
        final appInstalled = await _isSpecificAppInstalled(appPackage);
        if (!appInstalled) {
          return PaymentLaunchResult(
            success: false,
            transactionId: transactionId,
            message: '${_getAppDisplayName(appPackage)} app is not installed',
            errorCode: 'APP_NOT_INSTALLED',
          );
        }

        // Generate app-specific deep link
        String deepLink;
        switch (appPackage) {
          case 'phonepe':
            deepLink = _createPhonePeDeepLink(
              package.amount,
              transactionId,
              package.name,
            );
            break;
          case 'googlepay':
            deepLink = _createGooglePayDeepLink(
              package.amount,
              transactionId,
              package.name,
            );
            break;
          case 'paytm':
            deepLink = _createPaytmDeepLink(
              package.amount,
              transactionId,
              package.name,
            );
            break;
          case 'bhim':
            deepLink = _createBhimDeepLink(
              package.amount,
              transactionId,
              package.name,
            );
            break;
          default:
            deepLink = _createGenericUPILink(
              package.amount,
              transactionId,
              package.name,
            );
        }

        // Launch the UPI app
        final Uri uri = Uri.parse(deepLink);
        final launched = await launchUrl(
          uri,
          mode: LaunchMode.externalApplication,
        );

        if (launched) {
          // Start verification process
          _startPaymentPolling(transactionId);

          return PaymentLaunchResult(
            success: true,
            transactionId: transactionId,
            message: 'UPI app launched successfully',
          );
        } else {
          return PaymentLaunchResult(
            success: false,
            transactionId: transactionId,
            message: 'Failed to launch UPI app',
            errorCode: 'LAUNCH_FAILED',
          );
        }
      } else {
        // Demo mode
        await Future.delayed(const Duration(seconds: 1));
        return PaymentLaunchResult(
          success: true,
          transactionId: transactionId,
          message: 'Demo payment initiated',
        );
      }
    } catch (e) {
      return PaymentLaunchResult(
        success: false,
        transactionId: 'error',
        message: 'Error launching UPI app: ${e.toString()}',
        errorCode: 'LAUNCH_ERROR',
      );
    }
  }

  // Enhanced deep link creators with better formatting
  static String _createPhonePeDeepLink(
    double amount,
    String transactionId,
    String description,
  ) {
    return 'phonepe://pay?pa=$_merchantUpiId'
        '&pn=${Uri.encodeComponent(_merchantName)}'
        '&mc=5816'
        '&tid=$transactionId'
        '&tr=$transactionId'
        '&tn=${Uri.encodeComponent('SpinWin: $description')}'
        '&am=${amount.toStringAsFixed(2)}'
        '&cu=INR'
        '&mode=02'; // 02 for QR code based payment
  }

  static String _createGooglePayDeepLink(
    double amount,
    String transactionId,
    String description,
  ) {
    return 'tez://upi/pay?pa=$_merchantUpiId'
        '&pn=${Uri.encodeComponent(_merchantName)}'
        '&mc=5816'
        '&tid=$transactionId'
        '&tr=$transactionId'
        '&tn=${Uri.encodeComponent('SpinWin: $description')}'
        '&am=${amount.toStringAsFixed(2)}'
        '&cu=INR';
  }

  static String _createPaytmDeepLink(
    double amount,
    String transactionId,
    String description,
  ) {
    return 'paytmmp://pay?pa=$_merchantUpiId'
        '&pn=${Uri.encodeComponent(_merchantName)}'
        '&mc=5816'
        '&tid=$transactionId'
        '&tr=$transactionId'
        '&tn=${Uri.encodeComponent('SpinWin: $description')}'
        '&am=${amount.toStringAsFixed(2)}'
        '&cu=INR';
  }

  static String _createBhimDeepLink(
    double amount,
    String transactionId,
    String description,
  ) {
    return 'bhim://pay?pa=$_merchantUpiId'
        '&pn=${Uri.encodeComponent(_merchantName)}'
        '&mc=5816'
        '&tid=$transactionId'
        '&tr=$transactionId'
        '&tn=${Uri.encodeComponent('SpinWin: $description')}'
        '&am=${amount.toStringAsFixed(2)}'
        '&cu=INR';
  }

  static String _createGenericUPILink(
    double amount,
    String transactionId,
    String description,
  ) {
    return 'upi://pay?pa=$_merchantUpiId'
        '&pn=${Uri.encodeComponent(_merchantName)}'
        '&mc=5816'
        '&tid=$transactionId'
        '&tr=$transactionId'
        '&tn=${Uri.encodeComponent('SpinWin: $description')}'
        '&am=${amount.toStringAsFixed(2)}'
        '&cu=INR';
  }

  /// Clean up verification timers
  static void cancelVerification(String transactionId) {
    final timer = _verificationTimers[transactionId];
    if (timer != null) {
      timer.cancel();
      _verificationTimers.remove(transactionId);
    }
  }

  /// Get payment status without verification
  static PaymentStatus? getPaymentStatus(String transactionId) {
    return _paymentStatusCache[transactionId];
  }

  /// Returns list of available UPI apps with enhanced metadata
  static List<UPIApp> getAvailableUPIApps() {
    return [
      UPIApp(
        name: 'PhonePe',
        package: 'phonepe',
        icon: '📱',
        color: '#5F259F',
        deepLinkScheme: 'phonepe://',
        priority: 1,
      ),
      UPIApp(
        name: 'Google Pay',
        package: 'googlepay',
        icon: '💳',
        color: '#4285F4',
        deepLinkScheme: 'tez://',
        priority: 2,
      ),
      UPIApp(
        name: 'Paytm',
        package: 'paytm',
        icon: '💰',
        color: '#00BAF2',
        deepLinkScheme: 'paytmmp://',
        priority: 3,
      ),
      UPIApp(
        name: 'BHIM UPI',
        package: 'bhim',
        icon: '🏛️',
        color: '#FF6B35',
        deepLinkScheme: 'bhim://',
        priority: 4,
      ),
    ];
  }

  /// Checks if a specific UPI app is installed
  static Future<bool> isAppInstalled(String deepLinkScheme) async {
    try {
      final uri = Uri.parse('$deepLinkScheme//pay');
      return await canLaunchUrl(uri);
    } catch (e) {
      return false;
    }
  }

  /// Gets only installed UPI apps with improved detection
  static Future<List<UPIApp>> getInstalledUPIApps() async {
    final allApps = getAvailableUPIApps();
    final installedApps = <UPIApp>[];

    // In demo mode, return all apps as "installed"
    if (_isDemoMode) {
      return allApps..sort((a, b) => a.priority.compareTo(b.priority));
    }

    // For real mode, always add PhonePe and Google Pay since detection is unreliable
    // We'll add them and let the launch attempt handle any issues
    try {
      // Always add PhonePe and Google Pay as they are most common
      final phonepe = allApps.firstWhere((app) => app.package == 'phonepe');
      final googlepay = allApps.firstWhere((app) => app.package == 'googlepay');
      installedApps.addAll([phonepe, googlepay]);

      // Try to add Paytm if available
      try {
        final uri = Uri.parse('paytmmp://pay');
        if (await canLaunchUrl(uri)) {
          final paytm = allApps.firstWhere((app) => app.package == 'paytm');
          installedApps.add(paytm);
        }
      } catch (e) {
        print('Paytm detection skipped: $e');
      }

      print(
        '📱 UPI Apps Available: ${installedApps.map((app) => app.name).join(', ')}',
      );
    } catch (e) {
      print('Error setting up UPI apps: $e');
      // Fallback - add all common apps
      installedApps.addAll([
        allApps.firstWhere((app) => app.package == 'phonepe'),
        allApps.firstWhere((app) => app.package == 'googlepay'),
      ]);
    }

    // Sort by priority
    installedApps.sort((a, b) => a.priority.compareTo(b.priority));
    return installedApps;
  }

  /// Returns demo mode status
  static bool get isDemoMode => _isDemoMode;
}

/// Enhanced UPI App model with additional properties
class UPIApp {
  final String name;
  final String package;
  final String icon;
  final String color;
  final String deepLinkScheme;
  final int priority;

  UPIApp({
    required this.name,
    required this.package,
    required this.icon,
    required this.color,
    required this.deepLinkScheme,
    this.priority = 99,
  });
}

/// Payment status enum for tracking
enum PaymentStatus { pending, processing, completed, failed, cancelled }

/// Payment result model for better response handling
class PaymentResult {
  final bool success;
  final String transactionId;
  final String message;
  final String? errorCode;
  final DateTime timestamp;

  PaymentResult({
    required this.success,
    required this.transactionId,
    required this.message,
    this.errorCode,
  }) : timestamp = DateTime.now();
}

/// Payment launch result model for enhanced UPI app launching
class PaymentLaunchResult {
  final bool success;
  final String transactionId;
  final String message;
  final String? errorCode;
  final DateTime timestamp;

  PaymentLaunchResult({
    required this.success,
    required this.transactionId,
    required this.message,
    this.errorCode,
  }) : timestamp = DateTime.now();
}

/// Custom exception for UPI related errors
class UPIException implements Exception {
  final String message;
  final String? code;

  UPIException(this.message, {this.code});

  @override
  String toString() =>
      'UPIException: $message ${code != null ? '(Code: $code)' : ''}';
}
