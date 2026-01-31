// // 🎯 REAL-TIME UPI PAYMENT VERIFICATION - Quick Reference
// // ========================================================
//
// // ✅ CURRENT IMPLEMENTATION (Native Android Detection)
// // This is now automatically handled by the native MainActivity.kt
// // No manual detection needed - status comes directly from UPI app!
//
// Future<void> _launchUPIWithNativeVerification(RechargePackage package, GameProvider gameProvider) async {
//   final transactionId = 'SPIN${gameProvider.currentUser!.id}_${DateTime.now().millisecondsSinceEpoch}';
//   final upiUrl = "upi://pay?pa=akshma789@oksbi&pn=Akshma&am=${package.amount.toStringAsFixed(2)}&cu=INR&tn=${Uri.encodeComponent(package.name)}&tr=$transactionId";
//
//   try {
//     // ✅ This now uses native Android activity result!
//     final result = await UPIPaymentService.launchUPIPayment(
//       upiUrl: upiUrl,
//       transactionId: transactionId,
//       packageName: package.name,
//       amount: package.amount,
//       spins: package.spins,
//     );
//
//     // ✅ Result is automatically captured from UPI app response!
//     await _handlePaymentResult(result, package: package, gameProvider: gameProvider);
//
//   } catch (e) {
//     print("❌ Failed to launch UPI: $e");
//   }
// }
//
// // ========================================================
// // 📱 HOW IT WORKS BEHIND THE SCENES
// // ========================================================
//
// // 1️⃣ When UPI app returns, Android calls this (MainActivity.kt):
// /*
// override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
//     val response = data?.getStringExtra("response") ?: ""
//     val status = data?.getStringExtra("Status") ?: ""
//
//     // Automatically parses UPI response:
//     // "Status=SUCCESS&txnId=ABC123&amount=100.00"
//
//     when (resultCode) {
//         RESULT_OK -> paymentData["status"] = "success"
//         RESULT_CANCELED -> paymentData["status"] = "cancelled"
//         else -> paymentData["status"] = "failed"
//     }
//
//     // Sends result to Flutter via method channel
//     methodChannel?.invokeMethod("onPaymentResult", paymentData)
// }
// */
//
// // 2️⃣ Flutter receives the result automatically:
// /*
// UPIPaymentService.setPaymentResultCallback((result) {
//   // This callback fires when payment status is received
//   _handlePaymentResult(result);
// });
// */
//
// // ========================================================
// // 🔄 FALLBACK: Manual Status Detection (for edge cases)
// // ========================================================
//
// // Use this ONLY when native detection fails or for testing
// Future<bool> _detectPaymentStatus(String transactionId) async {
//   try {
//     print('🔍 Fallback: Detecting payment status for: $transactionId');
//
//     // 🌐 OPTION 1: Backend API Verification (RECOMMENDED for production)
//     // Replace this mock logic with your actual backend API call
//     final response = await http.post(
//       Uri.parse('https://your-api.com/verify-payment'),
//       headers: {'Content-Type': 'application/json'},
//       body: jsonEncode({
//         'transactionId': transactionId,
//         'merchantId': 'your_merchant_id',
//       }),
//     );
//
//     if (response.statusCode == 200) {
//       final data = jsonDecode(response.body);
//       return data['status'] == 'SUCCESS';
//     }
//
//     // 📦 OPTION 2: Check local pending transactions
//     final pending = await UPIPaymentService.getPendingTransactions();
//     final transaction = pending.firstWhere(
//       (t) => t.transactionId == transactionId,
//       orElse: () => throw Exception('Transaction not found'),
//     );
//
//     // 🔍 OPTION 3: Check with payment gateway API (if using one)
//     // final gatewayStatus = await PaymentGateway.verifyTransaction(transactionId);
//     // return gatewayStatus.isSuccess;
//
//     // ⚠️ CURRENT: Mock detection (REPLACE IN PRODUCTION!)
//     await Future.delayed(const Duration(seconds: 2));
//     final random = DateTime.now().millisecond;
//     return random % 5 != 0; // 80% success rate for testing
//
//   } catch (e) {
//     print('❌ Error detecting payment: $e');
//     return false;
//   }
// }
//
// // ========================================================
// // 🎯 PRODUCTION-READY VERSION
// // ========================================================
//
// // Replace the mock _detectPaymentStatus with this:
// Future<bool> _detectPaymentStatusProduction(String transactionId) async {
//   try {
//     // Step 1: Try backend verification first
//     final backendResult = await _verifyWithBackend(transactionId);
//     if (backendResult != null) {
//       return backendResult;
//     }
//
//     // Step 2: Check if transaction is in pending list
//     final pending = await UPIPaymentService.getPendingTransactions();
//     final hasPending = pending.any((t) => t.transactionId == transactionId);
//
//     if (!hasPending) {
//       // Transaction not found - likely failed
//       return false;
//     }
//
//     // Step 3: Wait and retry verification
//     await Future.delayed(const Duration(seconds: 5));
//     final retryResult = await _verifyWithBackend(transactionId);
//     return retryResult ?? false;
//
//   } catch (e) {
//     print('❌ Error in payment detection: $e');
//     return false;
//   }
// }
//
// Future<bool?> _verifyWithBackend(String transactionId) async {
//   try {
//     final response = await http.post(
//       Uri.parse('${API_BASE_URL}/api/payments/verify'),
//       headers: {
//         'Content-Type': 'application/json',
//         'Authorization': 'Bearer ${await getAuthToken()}',
//       },
//       body: jsonEncode({
//         'transaction_id': transactionId,
//         'timestamp': DateTime.now().toIso8601String(),
//       }),
//     ).timeout(const Duration(seconds: 10));
//
//     if (response.statusCode == 200) {
//       final data = jsonDecode(response.body);
//       return data['payment_status'] == 'SUCCESS' ||
//              data['payment_status'] == 'COMPLETED';
//     }
//
//     return null;
//   } catch (e) {
//     print('⚠️ Backend verification failed: $e');
//     return null;
//   }
// }
//
// // ========================================================
// // 📊 COMPLETE EXAMPLE: Payment Flow with Status Detection
// // ========================================================
//
// class PaymentFlowExample {
//   // ✅ METHOD 1: Using Native Detection (RECOMMENDED)
//   Future<void> paymentWithNativeDetection(RechargePackage package) async {
//     final transactionId = 'TXN${DateTime.now().millisecondsSinceEpoch}';
//     final upiUrl = "upi://pay?pa=merchant@upi&pn=Merchant&am=${package.amount}&cu=INR&tr=$transactionId";
//
//     try {
//       // Native detection automatically captures UPI app response
//       final result = await UPIPaymentService.launchUPIPayment(
//         upiUrl: upiUrl,
//         transactionId: transactionId,
//         packageName: package.name,
//         amount: package.amount,
//         spins: package.spins,
//       );
//
//       // Status is already known!
//       if (result.isSuccess) {
//         await addSpins(package.spins);
//         print('✅ Payment successful!');
//       } else if (result.isCancelled) {
//         print('⚠️ Payment cancelled by user');
//       } else if (result.isFailed) {
//         print('❌ Payment failed');
//       }
//     } catch (e) {
//       print('Error: $e');
//     }
//   }
//
//   // ✅ METHOD 2: With Manual Fallback Detection
//   Future<void> paymentWithFallbackDetection(RechargePackage package) async {
//     final transactionId = 'TXN${DateTime.now().millisecondsSinceEpoch}';
//     final upiUrl = "upi://pay?pa=merchant@upi&pn=Merchant&am=${package.amount}&cu=INR&tr=$transactionId";
//
//     try {
//       final result = await UPIPaymentService.launchUPIPayment(
//         upiUrl: upiUrl,
//         transactionId: transactionId,
//         packageName: package.name,
//         amount: package.amount,
//         spins: package.spins,
//       );
//
//       // If native detection returns unknown status, use fallback
//       if (result.status == 'unknown' || result.status == 'pending') {
//         print('🔍 Native detection unclear, using fallback...');
//
//         await Future.delayed(const Duration(seconds: 3));
//         final isSuccess = await _detectPaymentStatus(transactionId);
//
//         if (isSuccess) {
//           await addSpins(package.spins);
//           print('✅ Payment verified via fallback!');
//         } else {
//           print('❌ Payment failed (fallback verification)');
//         }
//       } else {
//         // Use native result
//         if (result.isSuccess) {
//           await addSpins(package.spins);
//         }
//       }
//     } catch (e) {
//       print('Error: $e');
//     }
//   }
//
//   // ✅ METHOD 3: Hybrid Approach (Native + Backend Verification)
//   Future<void> paymentWithHybridVerification(RechargePackage package) async {
//     final transactionId = 'TXN${DateTime.now().millisecondsSinceEpoch}';
//     final upiUrl = "upi://pay?pa=merchant@upi&pn=Merchant&am=${package.amount}&cu=INR&tr=$transactionId";
//
//     try {
//       // Step 1: Get native result
//       final result = await UPIPaymentService.launchUPIPayment(
//         upiUrl: upiUrl,
//         transactionId: transactionId,
//         packageName: package.name,
//         amount: package.amount,
//         spins: package.spins,
//       );
//
//       // Step 2: Always verify with backend for security
//       final backendVerified = await _verifyWithBackend(transactionId);
//
//       // Step 3: Both must agree for success
//       if (result.isSuccess && backendVerified == true) {
//         await addSpins(package.spins);
//         print('✅ Payment verified: Native ✓ Backend ✓');
//       } else if (result.isSuccess && backendVerified == false) {
//         print('⚠️ WARNING: Native says success but backend says failed!');
//         // Mark for manual review
//       } else if (result.isFailed || backendVerified == false) {
//         print('❌ Payment failed');
//       } else {
//         print('⏳ Payment pending verification');
//       }
//     } catch (e) {
//       print('Error: $e');
//     }
//   }
//
//   Future<void> addSpins(int spins) async {
//     // Add spins to user account
//   }
// }
//
// // ========================================================
// // 🎯 KEY TAKEAWAYS
// // ========================================================
//
// /*
// ✅ NATIVE DETECTION (MainActivity.kt):
//    - Automatically captures UPI app response
//    - Works with onActivityResult()
//    - No manual detection needed!
//    - Most reliable method
//
// ✅ FALLBACK DETECTION (_detectPaymentStatus):
//    - Use when native detection fails
//    - Should call backend API
//    - Don't rely on client-side checks alone
//
// ✅ PRODUCTION BEST PRACTICE:
//    1. Use native detection as primary
//    2. Always verify with backend API
//    3. Store all transactions in database
//    4. Implement webhook from payment gateway
//    5. Add manual reconciliation for disputes
//
// ⚠️ NEVER rely only on client-side status!
//    Always verify payments on your backend server.
// */
//
