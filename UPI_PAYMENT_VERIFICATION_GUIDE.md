# UPI Payment Verification - Implementation Guide

## Overview
This implementation provides **real-time UPI payment verification** in Flutter using native Android method channels. It detects payment success/failure when users return from UPI apps **without using any third-party payment gateway APIs**.

## 🎯 Key Features

### ✅ Native Payment Detection
- Captures UPI app responses using Android's `onActivityResult`
- Parses payment status from intent data
- Handles success, failure, cancelled, and pending states

### ✅ Automatic Status Detection
- Uses method channels to communicate between Android and Flutter
- Real-time callbacks when app resumes after payment
- Local storage for pending transaction tracking

### ✅ Robust Error Handling
- Fallback mechanisms for unknown statuses
- Transaction persistence for interrupted payments
- Automatic cleanup of completed transactions

## 📁 Files Modified/Created

### 1. **MainActivity.kt** (Native Android)
**Path:** `android/app/src/main/kotlin/com/example/rozana_cash/MainActivity.kt`

**Key Functions:**
- `launchUPIIntent()` - Launches UPI apps and waits for result
- `onActivityResult()` - Captures payment response from UPI apps
- `parseUPIResponse()` - Extracts payment status from response data
- `onNewIntent()` - Handles deep link callbacks

**UPI Response Parsing:**
```kotlin
// Extracts these fields from UPI response:
- status (success/failed/cancelled)
- transactionId (txnId/txnRef)
- responseCode
- approvalRefNo
- amount
```

### 2. **upi_payment_service.dart** (Flutter Service)
**Path:** `lib/services/upi_payment_service.dart`

**Key Classes:**

#### `UPIPaymentResult`
Represents the payment result with convenience getters:
```dart
result.isSuccess    // true if payment succeeded
result.isFailed     // true if payment failed
result.isCancelled  // true if user cancelled
result.isPending    // true if payment is processing
```

#### `UPIPaymentService`
Main service class with methods:

**Core Methods:**
```dart
// Initialize service and set up listeners
await UPIPaymentService.initialize();

// Launch UPI payment with native verification
final result = await UPIPaymentService.launchUPIPayment(
  upiUrl: upiUrl,
  transactionId: transactionId,
  packageName: package.name,
  amount: package.amount,
  spins: package.spins,
);

// Set callback for async payment results
UPIPaymentService.setPaymentResultCallback((result) {
  // Handle payment result
});
```

**Transaction Management:**
```dart
// Get pending transactions
final pending = await UPIPaymentService.getPendingTransactions();

// Check for stale transactions (>30 mins)
final stale = await UPIPaymentService.getStalePendingTransactions();

// Clear all pending transactions
await UPIPaymentService.clearAllPendingTransactions();
```

### 3. **recharge_screen.dart** (Updated UI)
**Path:** `lib/screens/recharge_screen.dart`

**Key Updates:**

#### Lifecycle Management
```dart
@override
void initState() {
  super.initState();
  WidgetsBinding.instance.addObserver(this);
  _initializeUPIService();
}

@override
void didChangeAppLifecycleState(AppLifecycleState state) {
  if (state == AppLifecycleState.resumed) {
    _checkPendingTransactions(); // Check when app resumes
  }
}
```

#### Payment Flow
```dart
// 1. User taps package
_instantPayment(package, gameProvider);

// 2. Launch UPI with native verification
_launchUPIWithNativeVerification(package, gameProvider);

// 3. Get result from native
final result = await UPIPaymentService.launchUPIPayment(...);

// 4. Handle result automatically
_handlePaymentResult(result);
```

## 🔄 Payment Flow Diagram

```
┌─────────────────────────────────────────────────────────────┐
│                    User Taps "Buy Now"                      │
└──────────────────────┬──────────────────────────────────────┘
                       │
                       ▼
┌─────────────────────────────────────────────────────────────┐
│  Flutter: Create transaction ID & UPI URL                   │
│  Save pending transaction to local storage                  │
└──────────────────────┬──────────────────────────────────────┘
                       │
                       ▼
┌─────────────────────────────────────────────────────────────┐
│  Native: Launch UPI app with startActivityForResult()       │
└──────────────────────┬──────────────────────────────────────┘
                       │
                       ▼
┌─────────────────────────────────────────────────────────────┐
│            User completes payment in UPI app                │
└──────────────────────┬──────────────────────────────────────┘
                       │
                       ▼
┌─────────────────────────────────────────────────────────────┐
│  Native: onActivityResult() captures response               │
│  Parse status, txnId, amount from intent data               │
└──────────────────────┬──────────────────────────────────────┘
                       │
                       ▼
┌─────────────────────────────────────────────────────────────┐
│  Native → Flutter: Send result via method channel           │
└──────────────────────┬──────────────────────────────────────┘
                       │
                       ▼
┌─────────────────────────────────────────────────────────────┐
│  Flutter: Process result based on status                    │
│  ✅ Success → Add spins & show success dialog              │
│  ❌ Failed → Show retry dialog                             │
│  ⚠️ Cancelled → Prompt to try again                        │
│  ⏳ Pending → Save for later verification                  │
└─────────────────────────────────────────────────────────────┘
```

## 🚀 How to Use

### Basic Implementation

```dart
// In your payment screen
Future<void> processPayment(RechargePackage package) async {
  final transactionId = 'TXN${DateTime.now().millisecondsSinceEpoch}';
  final upiUrl = "upi://pay?pa=merchant@upi&pn=Merchant&am=${package.amount}&cu=INR&tn=Payment&tr=$transactionId";

  try {
    // Launch UPI payment
    final result = await UPIPaymentService.launchUPIPayment(
      upiUrl: upiUrl,
      transactionId: transactionId,
      packageName: package.name,
      amount: package.amount,
      spins: package.spins,
    );

    // Handle result
    if (result.isSuccess) {
      // Payment successful - add credits
      await addSpinsToAccount(package.spins);
      showSuccessDialog();
    } else if (result.isCancelled) {
      // User cancelled
      showCancelledDialog();
    } else if (result.isFailed) {
      // Payment failed
      showFailedDialog();
    } else if (result.isPending) {
      // Payment pending - will verify later
      showPendingDialog();
    }
  } catch (e) {
    showErrorDialog('Payment error: $e');
  }
}
```

### Advanced: With Callbacks

```dart
@override
void initState() {
  super.initState();
  
  // Initialize service
  UPIPaymentService.initialize();
  
  // Set callback for async results (when app resumes)
  UPIPaymentService.setPaymentResultCallback((result) {
    print('Async payment result: ${result.status}');
    _handlePaymentResult(result);
  });
}

@override
void dispose() {
  // Clean up callback
  UPIPaymentService.clearPaymentResultCallback();
  super.dispose();
}
```

### Check Pending Transactions on App Start

```dart
Future<void> checkPendingPayments() async {
  final pending = await UPIPaymentService.getPendingTransactions();
  
  if (pending.isNotEmpty) {
    // Show notification about pending payments
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Pending Payments'),
        content: Text('You have ${pending.length} payments being verified.'),
      ),
    );
    
    // Optionally verify with backend
    for (var txn in pending) {
      await verifyWithBackend(txn.transactionId);
    }
  }
}
```

## 🔍 How Payment Detection Works

### 1. **Activity Result Method (Primary)**
When UPI apps return control, Android calls `onActivityResult()`:

```kotlin
override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
    if (requestCode == UPI_PAYMENT_REQUEST_CODE) {
        val response = data?.getStringExtra("response") ?: ""
        
        // Parse response string like:
        // "Status=SUCCESS&txnId=ABC123&amount=100.00"
        
        when (resultCode) {
            RESULT_OK -> // Payment completed
            RESULT_CANCELED -> // User cancelled
            else -> // Payment failed
        }
    }
}
```

### 2. **Deep Link Method (Fallback)**
Some UPI apps return via deep links:

```kotlin
override fun onNewIntent(intent: Intent) {
    intent.data?.let { uri ->
        // Parse URI parameters
        val status = uri.getQueryParameter("status")
        val txnId = uri.getQueryParameter("txnId")
    }
}
```

### 3. **Lifecycle Detection (App Resume)**
When app resumes without result:

```dart
@override
void didChangeAppLifecycleState(AppLifecycleState state) {
  if (state == AppLifecycleState.resumed) {
    // Check if payment was completed
    _checkPendingTransactions();
  }
}
```

## 📊 Payment Status Codes

| Status | Description | Action |
|--------|-------------|--------|
| **success** | Payment completed successfully | Add spins, show success |
| **failed** / **failure** | Payment failed | Show retry option |
| **cancelled** / **canceled** | User cancelled | Prompt to try again |
| **pending** / **submitted** | Processing | Save for later verification |
| **unknown** | Unable to determine | Check with backend API |

## ⚠️ Important Notes

### Limitations of UPI Intent Detection

1. **Not all UPI apps send responses** - Some apps don't return proper intent data
2. **Response format varies** - Different UPI apps use different formats
3. **No guarantee of delivery** - User might force close the app

### Recommended Production Implementation

**For Production, you MUST implement backend verification:**

```dart
Future<bool> verifyPaymentWithBackend(String transactionId) async {
  // Call your backend API to verify with bank/payment gateway
  final response = await http.post(
    Uri.parse('https://yourapi.com/verify-payment'),
    body: {'transactionId': transactionId},
  );
  
  return response.data['status'] == 'success';
}
```

**Replace the mock detection:**
```dart
// In recharge_screen.dart, replace this:
Future<bool> _detectPaymentStatus(String transactionId) async {
  // Mock detection (80% success rate)
  final random = DateTime.now().millisecond;
  return random % 5 != 0;
}

// With real backend call:
Future<bool> _detectPaymentStatus(String transactionId) async {
  return await verifyPaymentWithBackend(transactionId);
}
```

## 🛠️ Testing

### Test Scenarios

1. **Successful Payment**
   - Select a package → Complete payment in UPI app
   - App should show success and add spins

2. **Cancelled Payment**
   - Select a package → Cancel in UPI app
   - App should show cancelled dialog

3. **App Kill During Payment**
   - Select a package → Kill app during payment
   - Reopen app → Should detect pending transaction

4. **Network Issues**
   - Select a package → Turn off internet
   - App should save pending transaction

### Debug Logs

Check logs for payment flow:
```
🚀 Launching UPI payment: SPIN123_1234567890
✅ UPI payment launched: ₹100 for Package 1
📲 Payment result received: success
✅ Payment successful - 10 spins added automatically
```

## 🔒 Security Considerations

1. **Always verify payments on backend** - Don't trust client-side status alone
2. **Store transaction IDs** - For reconciliation and dispute resolution
3. **Implement rate limiting** - Prevent payment spam
4. **Encrypt sensitive data** - Don't log UPI IDs or amounts
5. **Add server-side validation** - Before crediting user accounts

## 📝 Integration with Backend

When ready to integrate with your backend:

```dart
// In upi_payment_service.dart, update detectPaymentStatusFallback():
static Future<UPIPaymentResult> detectPaymentStatusFallback(String transactionId) async {
  try {
    // Call your backend API
    final response = await http.post(
      Uri.parse('${API_BASE_URL}/verify-payment'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'transactionId': transactionId}),
    );
    
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return UPIPaymentResult(
        status: data['status'],
        transactionId: transactionId,
        message: data['message'],
      );
    }
  } catch (e) {
    print('❌ Backend verification error: $e');
  }
  
  return UPIPaymentResult(status: 'pending', message: 'Verification in progress');
}
```

## 🎉 Summary

This implementation provides:

✅ **Real-time detection** of UPI payment status  
✅ **Native Android integration** via method channels  
✅ **Automatic status parsing** from UPI app responses  
✅ **Local transaction tracking** for interrupted payments  
✅ **Clean UI feedback** for all payment states  
✅ **Production-ready structure** for backend integration  

The system works **without any third-party payment gateway**, detecting payment status directly from UPI app responses using Android's native activity results!

