import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/PostApis.dart';
import '../providers/game_provider.dart';
import '../services/upi_service.dart';
import '../services/upi_payment_service.dart';
import '../widgets/casino_widgets.dart';
import '../models/transaction_model.dart';

class RechargeScreen extends StatefulWidget {
  const RechargeScreen({super.key});

  @override
  State<RechargeScreen> createState() => _RechargeScreenState();
}

class _RechargeScreenState extends State<RechargeScreen>
    with WidgetsBindingObserver {
  RechargePackage? _selectedPackage;
  bool _isProcessing = false;
  List<UPIApp> _installedApps = [];
  List<RechargePackage> _dynamicPackages = [];
  UPIPaymentResult? _lastPaymentResult;
  String? upiId;
  late Razorpay _razorpay;

  @override
  void initState() {
    super.initState();
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess); _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError); _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
    WidgetsBinding.instance.addObserver(this);

   // _initializeUPIService();
    _loadInstalledApps();
    Future.microtask(() {
      Provider.of<GameProvider>(context, listen: false).loadRechargePackages();
    });
    // _generateDynamicPackages();
    _checkPendingTransactions();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    UPIPaymentService.clearPaymentResultCallback();
    _razorpay.clear();
    super.dispose();
  }
  void _handlePaymentSuccess(PaymentSuccessResponse response) { print("✅ Payment Successful: ${response.paymentId}"); ScaffoldMessenger.of(context).showSnackBar( const SnackBar(content: Text("Payment Successful!")), ); // TODO: backend confirm API call karo yahan
   }
   void _handlePaymentError(PaymentFailureResponse response) { print("❌ Payment Failed: ${response.code} - ${response.message}"); ScaffoldMessenger.of(context).showSnackBar( const SnackBar(content: Text("Payment Failed!")), ); }
   void _handleExternalWallet(ExternalWalletResponse response) { print("💳 External Wallet Selected: ${response.walletName}"); }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    // When app resumes, check for pending transactions
    if (state == AppLifecycleState.resumed) {
      print('🔄 App resumed - checking for payment updates');
      _checkPendingTransactions();
    }
  }

  // void _initializeUPIService() async {
  //   await UPIPaymentService.initialize();
  //   upiId = await getUpiId();

  //   // Set callback for payment results
  //   UPIPaymentService.setPaymentResultCallback((result) {
  //     print('📲 Payment callback received: ${result.status}');
  //     _handlePaymentResult(result);
  //   });
  // }

  void _checkPendingTransactions() async {
    final pending = await UPIPaymentService.getPendingTransactions();
    if (pending.isNotEmpty) {
      print('⏳ Found ${pending.length} pending transactions');
      // You can show a dialog or notification about pending transactions
    }
  }

  void _loadInstalledApps() async {
    final apps = await UPIService.getInstalledUPIApps();
    setState(() {
      _installedApps = apps;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<GameProvider>(
      builder: (context, gameProvider, child) {
        return Scaffold(
          body: CasinoBackground(
            child: SafeArea(
              child: Column(
                children: [
                  // Header
                  _buildHeader(context),

                  // Content
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Current balance
                          BalanceCard(
                            balance: gameProvider.userBalance,
                            spins: gameProvider.availableSpins,
                          ),

                          const SizedBox(height: 30),

                          // Recharge packages with direct payment
                          _buildSimpleRechargePackages(gameProvider),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          const SizedBox(width: 16),
          const Expanded(
            child: NeonText(
              text: '💰 QUICK RECHARGE',
              fontSize: 24,
              fontWeight: FontWeight.bold,
              glowing: true,
            ),
          ),
        ],
      ),
    );
  }

  //
  Widget _buildSimpleRechargePackages(GameProvider gameProvider) {
    final packagesToShow = gameProvider.rechargePackages;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const NeonText(
              text: '📦 RECHARGE PACKS',
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: CasinoTheme.primaryGold,
            ),
            Spacer(), // ✅ const hata diya
          ],
        ),
        const SizedBox(height: 16),

        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.75,
          ),
          itemCount: packagesToShow.length,
          itemBuilder: (context, index) {
            final package = packagesToShow[index];
            return GestureDetector(
              onTap: _isProcessing
                  ? null
                  : () => _instantPayment(package, gameProvider),
              child: CasinoCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    NeonText(
                      text: 'Spins ${package.spins}',
                      fontSize: 20,
                      fontWeight: FontWeight.w500,
                      color: CasinoTheme.primaryGold,
                      glowing: true,
                    ),
                    NeonText(
                      text: '₹${package.amount.toStringAsFixed(0)}',
                      fontSize: 20,
                      fontWeight: FontWeight.w500,
                      color: CasinoTheme.textDark,
                      glowing: true,
                    ),
                    Spacer(), // ✅ const hata diya
                    GestureDetector(
                      onTap: () async {
                        final gameProvider = Provider.of<GameProvider>(
                          context,
                          listen: false,
                        );

                        try {
                          // 🚀 Call backend recharge init API
                          await gameProvider.rechargeInit(package);

                          // ✅ Show success message
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                "Recharge successful! ${package.spins} spins added.",
                                style: const TextStyle(color: Colors.white),
                              ),
                              backgroundColor: Colors.green,
                            ),
                          );
                        } catch (e) {
                          // ❌ Show error message
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text("Recharge failed: $e"),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: CasinoTheme.neonGreen.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: CasinoTheme.neonGreen,
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.payment,
                              color: CasinoTheme.neonGreen,
                              size: 16,
                            ),
                            const SizedBox(width: 6),
                            const NeonText(
                              text: 'Buy Now',
                              fontSize: 12,
                              color: CasinoTheme.neonGreen,
                              fontWeight: FontWeight.bold,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),

        const SizedBox(height: 80),
      ],
    );
  }

  void _instantPayment(
    RechargePackage package,
    GameProvider gameProvider,
  ) async {
    if (_isProcessing) return;

    setState(() {
      _isProcessing = true;
    });

    try {
      print('🚀 Starting UPI payment for ${package.name} - ₹${package.amount}');

      // Launch UPI payment with native handling
      await _launchUPIWithNativeVerification(package, gameProvider);
    } catch (e) {
      print('❌ Payment error: $e');
      _showErrorDialog('Payment failed: ${e.toString()}');
    } finally {
      setState(() {
        _isProcessing = false;
      });
    }
  }

  Future<void> _launchUPIWithNativeVerification(
    RechargePackage package,
    GameProvider gameProvider,
  ) async {
    final transactionId =
        'SPIN${gameProvider.currentUser!.id}_${DateTime.now().millisecondsSinceEpoch}';

    final upiUrl =
        "upi://pay?pa=${upiId != 'error' ? upiId : 'kanwar.multan@ptaxis'}&pn=Akshma&am=${package.amount.toStringAsFixed(2)}&cu=INR&tn=${Uri.encodeComponent(package.name)}&tr=$transactionId";

    // Show loading dialog
    _showPaymentProcessingDialog(package);

    try {
      // Launch UPI payment using native method channel
      final result = await UPIPaymentService.launchUPIPayment(
        upiUrl: upiUrl,
        transactionId: transactionId,
        packageName: package.name,
        amount: package.amount,
        spins: package.spins,
      );

      // Close loading dialog
      if (mounted) Navigator.of(context).pop();

      // Handle the result
      await _handlePaymentResult(
        result,
        package: package,
        gameProvider: gameProvider,
        transactionId: transactionId,
      );
    } catch (e) {
      if (mounted) Navigator.of(context).pop();
      print("❌ Failed to launch UPI: $e");
      _showErrorDialog('Failed to launch UPI app: $e');
    }
  }

  void _showPaymentProcessingDialog(RechargePackage package) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: CasinoTheme.darkPurple,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: CasinoTheme.primaryGold, width: 2),
        ),
        title: const NeonText(
          text: '💳 Processing Payment',
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(
                CasinoTheme.primaryGold,
              ),
            ),
            const SizedBox(height: 16),
            const NeonText(
              text: 'Complete payment in UPI app...',
              color: CasinoTheme.textLight,
              fontSize: 14,
            ),
            const SizedBox(height: 8),
            NeonText(
              text: 'Amount: ₹${package.amount.toStringAsFixed(0)}',
              color: CasinoTheme.primaryGold,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handlePaymentResult(
    UPIPaymentResult result, {
    RechargePackage? package,
    GameProvider? gameProvider,
    String? transactionId,
  }) async {
    _lastPaymentResult = result;

    // If package info not provided, try to get from pending transactions
    if (package == null && transactionId != null) {
      final pending = await UPIPaymentService.getPendingTransactions();
      final pendingTxn = pending.firstWhere(
        (t) => t.transactionId == transactionId,
        orElse: () => pending.first,
      );

      // Reconstruct package from pending transaction
      package = RechargePackage(
        name: pendingTxn.packageName,
        spins: pendingTxn.spins,
        amount: pendingTxn.amount,
        id: '',
        description: '',
      );
    }

    if (package == null) {
      print('❌ Cannot process result without package info');
      return;
    }

    gameProvider ??= Provider.of<GameProvider>(context, listen: false);

    if (result.isSuccess) {
      // Payment successful
      await _processSuccessfulPayment(
        package,
        gameProvider,
        transactionId ?? result.transactionId ?? 'UNKNOWN',
      );
    } else if (result.isCancelled) {
      // Payment cancelled
      _showPaymentCancelledDialog(package);
    } else if (result.isFailed) {
      // Payment failed
      _showPaymentFailedDialog(package);
    } else if (result.isPending) {
      // Payment pending - show waiting dialog
      _showPaymentPendingDialog(
        package,
        transactionId ?? result.transactionId ?? '',
      );
    } else {
      // Unknown status
      _showPaymentUnknownDialog(package);
    }
  }

  void _showPaymentCancelledDialog(RechargePackage package) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: CasinoTheme.darkPurple,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: CasinoTheme.warningOrange, width: 2),
        ),
        title: const NeonText(
          text: '⚠️ PAYMENT CANCELLED',
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: CasinoTheme.warningOrange,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(
                Icons.cancel_outlined,
                color: CasinoTheme.warningOrange,
                size: 48,
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            const SizedBox(height: 16),
            NeonText(
              text:
                  'You cancelled the payment of ₹${package.amount.toStringAsFixed(0)}.',
              fontSize: 16,
              color: Colors.white70,
            ),
          ],
        ),
        actions: [
          CasinoButton(
            text: 'TRY AGAIN',
            onPressed: () {
              Navigator.of(context).pop();
              _instantPayment(
                package,
                Provider.of<GameProvider>(context, listen: false),
              );
            },
            color: CasinoTheme.neonGreen,
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const NeonText(text: 'CLOSE', color: Colors.white54),
          ),
        ],
      ),
    );
  }

  void _showPaymentPendingDialog(
    RechargePackage package,
    String transactionId,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: CasinoTheme.darkPurple,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: CasinoTheme.primaryGold, width: 2),
        ),
        title: const NeonText(
          text: '⏳ PAYMENT PENDING',
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: CasinoTheme.primaryGold,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.hourglass_empty,
              color: CasinoTheme.primaryGold,
              size: 48,
            ),
            const SizedBox(height: 16),
            NeonText(
              text:
                  'Payment of ₹${package.amount.toStringAsFixed(0)} is being processed.',
              fontSize: 16,
              color: Colors.white70,
            ),
            const SizedBox(height: 8),
            const NeonText(
              text: 'Spins will be added once payment is confirmed.',
              fontSize: 14,
              color: Colors.white54,
            ),
            const SizedBox(height: 8),
            NeonText(
              text: 'TxnID: ${transactionId.substring(0, 20)}...',
              fontSize: 10,
              color: Colors.white38,
            ),
          ],
        ),
        actions: [
          CasinoButton(
            text: 'OK',
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  void _showPaymentUnknownDialog(RechargePackage package) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: CasinoTheme.darkPurple,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: CasinoTheme.crimsonRed, width: 2),
        ),
        title: const NeonText(
          text: '❓ PAYMENT STATUS UNKNOWN',
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: CasinoTheme.warningOrange,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.help_outline,
              color: CasinoTheme.warningOrange,
              size: 48,
            ),
            const SizedBox(height: 16),
            const NeonText(
              text: 'Unable to determine payment status.',
              fontSize: 16,
              color: Colors.white70,
            ),
            const SizedBox(height: 8),
            const NeonText(
              text:
                  'If amount was deducted, spins will be added automatically. Otherwise, please try again.',
              fontSize: 14,
              color: Colors.white54,
            ),
          ],
        ),
        actions: [
          CasinoButton(
            text: 'OK',
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  // void _instantPayment(RechargePackage package, GameProvider gameProvider) async {
  //   setState(() {
  //     _isProcessing = true;
  //   });
  //
  //   try {
  //     print('🚀 Direct payment launch for ${package.name} - ₹${package.amount}');
  //
  //     // Launch UPI payment directly
  //     await _launchUPIDynamic(package, gameProvider);
  //
  //     // Show payment completion dialog
  //     // _showPaymentCompletionDialog(package, gameProvider);
  //
  //   } catch (e) {
  //     print('Payment error: $e');
  //     _showErrorDialog('Payment failed: ${e.toString()}');
  //   } finally {
  //     setState(() {
  //       _isProcessing = false;
  //     });
  //   }
  // }

  Future<void> _launchUPIDynamic(
    RechargePackage package,
    GameProvider gameProvider,
  ) async {
    // Generate dynamic transaction ID
    final transactionId =
        'SPIN${gameProvider.currentUser!.id}_${DateTime.now().millisecondsSinceEpoch}';

    // Create dynamic UPI URL
    final uri = Uri.parse(
      "upi://pay?pa=akshma789@oksbi&pn=Akshma&am=${package.amount.toStringAsFixed(2)}&cu=INR&tn=${Uri.encodeComponent(package.name)}&tr=$transactionId",
    );

    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
      print('✅ UPI payment launched: ₹${package.amount} for ${package.name}');

      // Start automatic payment verification after UPI launch
      _startAutomaticPaymentVerification(package, gameProvider, transactionId);
    } catch (e) {
      print("❌ Failed to launch UPI app: $e");
      rethrow;
    }
  }

  void _startAutomaticPaymentVerification(
    RechargePackage package,
    GameProvider gameProvider,
    String transactionId,
  ) async {
    // Show automatic verification dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: CasinoTheme.darkPurple,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: CasinoTheme.primaryGold, width: 2),
        ),
        title: const NeonText(
          text: '🔄 Auto-Verifying Payment',
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(
                CasinoTheme.primaryGold,
              ),
            ),
            const SizedBox(height: 16),
            const NeonText(
              text: 'Checking payment status...',
              color: CasinoTheme.textLight, // Changed from white70 to gray
              fontSize: 14,
            ),
            const SizedBox(height: 8),
            NeonText(
              text: 'Amount: ₹${package.amount.toStringAsFixed(0)}',
              color: CasinoTheme.primaryGold,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ],
        ),
      ),
    );

    // Wait for user to complete payment (simulate bank response time)
    await Future.delayed(const Duration(seconds: 8));

    // Auto-detect payment status
    final paymentSuccess = await _detectPaymentStatus(transactionId);

    // Close verification dialog
    Navigator.of(context).pop();

    if (paymentSuccess) {
      // Payment successful - add spins automatically
      await _processSuccessfulPayment(package, gameProvider, transactionId);
    } else {
      // Payment failed - show error
      _showPaymentFailedDialog(package);
    }
  }

  Future<bool> _detectPaymentStatus(String transactionId) async {
    try {
      // In real implementation, this would check with your payment gateway/bank API
      // For now, simulating payment detection (80% success rate for testing)

      print('🔍 Detecting payment status for transaction: $transactionId');

      // Simulate API call to payment verification service
      await Future.delayed(const Duration(seconds: 2));

      // Mock payment detection logic (replace with real API call)
      final random = DateTime.now().millisecond;
      final isSuccess = random % 5 != 0; // 80% success rate

      print(
        isSuccess
            ? '✅ Payment detected as successful'
            : '❌ Payment detected as failed',
      );

      return isSuccess;
    } catch (e) {
      print('❌ Error detecting payment: $e');
      return false;
    }
  }

  Future<void> _processSuccessfulPayment(
    RechargePackage package,
    GameProvider gameProvider,
    String transactionId,
  ) async {
    try {
      // Add spins to user account
      await gameProvider.rechargeAccount(package);

      // Show success dialog with automatic spin addition
      _showAutoSuccessDialog(package, transactionId);

      createTransaction('wallet_topup', package.amount, transactionId);

      print(
        '✅ Payment successful - ${package.spins} spins added automatically',
      );
    } catch (e) {
      print('❌ Error processing successful payment: $e');
      _showErrorDialog(
        'Payment was successful but failed to add spins. Contact support.',
      );
    }
  }

  void _showAutoSuccessDialog(RechargePackage package, String transactionId) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: CasinoTheme.winGradient,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: CasinoTheme.primaryGold, width: 3),
            boxShadow: [
              BoxShadow(
                color: CasinoTheme.neonGreen.withOpacity(0.6),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.check_circle,
                size: 60,
                color: CasinoTheme.primaryGold,
              ),
              const SizedBox(height: 20),
              const NeonText(
                text: '🎉 PAYMENT SUCCESSFUL! 🎉',
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              const SizedBox(height: 16),
              NeonText(
                text: '${package.spins} spins added automatically!',
                fontSize: 16,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
              const SizedBox(height: 8),
              NeonText(
                text: 'Transaction ID: ${transactionId.substring(0, 16)}...',
                fontSize: 10,
                color: Colors.white,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: CasinoButton(
                  text: 'START SPINNING! 🎰',
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  color: CasinoTheme.primaryGold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showPaymentFailedDialog(RechargePackage package) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: CasinoTheme.darkPurple,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: CasinoTheme.crimsonRed, width: 2),
        ),
        title: const NeonText(
          text: '❌ PAYMENT FAILED',
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: CasinoTheme.crimsonRed,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              color: CasinoTheme.crimsonRed,
              size: 48,
            ),
            const SizedBox(height: 16),
            NeonText(
              text:
                  'Payment of ₹${package.amount.toStringAsFixed(0)} was not successful.',
              fontSize: 16,
              color: Colors.black,
            ),
            const SizedBox(height: 8),
            const NeonText(
              text: 'No amount has been deducted from your account.',
              fontSize: 14,
              color: Colors.black,
            ),
          ],
        ),
        actions: [
          CasinoButton(
            text: 'TRY AGAIN',
            onPressed: () {
              Navigator.of(context).pop();
              // Retry payment for the same package
              _instantPayment(
                package,
                Provider.of<GameProvider>(context, listen: false),
              );
            },
            color: CasinoTheme.neonGreen,
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const NeonText(text: 'CLOSE', color: Colors.white54),
          ),
        ],
      ),
    );
  }

  void _showPaymentCompletionDialog(
    RechargePackage package,
    GameProvider gameProvider,
  ) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: CasinoTheme.darkPurple,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: CasinoTheme.primaryGold, width: 2),
        ),
        title: const NeonText(
          text: '💳 Complete Payment',
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.phone_android,
              color: CasinoTheme.primaryGold,
              size: 48,
            ),
            const SizedBox(height: 16),
            NeonText(
              text:
                  'Complete payment of ₹${package.amount.toStringAsFixed(0)} in your UPI app',
              fontSize: 16,
              color: Colors.white70,
            ),
            const SizedBox(height: 8),
            NeonText(
              text: '${package.spins} spins will be added',
              fontSize: 14,
              color: CasinoTheme.neonGreen,
            ),
          ],
        ),
        actions: [
          CasinoButton(
            text: 'PAYMENT DONE',
            onPressed: () => _confirmInstantPayment(package, gameProvider),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const NeonText(text: 'CANCEL', color: Colors.white54),
          ),
        ],
      ),
    );
  }

  void _confirmInstantPayment(
    RechargePackage package,
    GameProvider gameProvider,
  ) async {
    Navigator.of(context).pop(); // Close completion dialog

    // Show verification loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: CasinoTheme.darkPurple,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(
                CasinoTheme.primaryGold,
              ),
            ),
            const SizedBox(height: 16),
            const NeonText(
              text: 'Processing payment...',
              color: Colors.white70,
            ),
          ],
        ),
      ),
    );

    try {
      // Simulate payment processing
      await Future.delayed(const Duration(seconds: 2));

      // Close verification dialog
      Navigator.of(context).pop();

      // Process recharge
      await gameProvider.rechargeAccount(package);

      // Show success
      _showSuccessDialog(
        package,
        'SPIN${DateTime.now().millisecondsSinceEpoch}',
      );
    } catch (e) {
      Navigator.of(context).pop();
      _showErrorDialog(
        'Payment verification failed. If money was deducted, contact support.',
      );
    }
  }

  void _showSuccessDialog(RechargePackage package, String transactionId) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: CasinoTheme.winGradient,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: CasinoTheme.primaryGold, width: 3),
            boxShadow: [
              BoxShadow(
                color: CasinoTheme.neonGreen.withOpacity(0.6),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.check_circle,
                size: 60,
                color: CasinoTheme.primaryGold,
              ),
              const SizedBox(height: 20),
              const NeonText(
                text: '🎉 PAYMENT SUCCESS! 🎉',
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              const SizedBox(height: 16),
              NeonText(
                text: '${package.spins} spins added!',
                fontSize: 14,
                color: Colors.white70,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: CasinoButton(
                  text: 'START SPINNING!',
                  onPressed: () {
                    Navigator.of(context).pop();
                    Navigator.of(context).pop();
                  },
                  color: CasinoTheme.primaryGold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: CasinoTheme.darkPurple,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: CasinoTheme.primaryGold, width: 2),
        ),
        title: const NeonText(
          text: '❌ Payment Error',
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: CasinoTheme.crimsonRed,
        ),
        content: NeonText(text: message, color: Colors.white70),
        actions: [
          CasinoButton(
            text: 'OK',
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
