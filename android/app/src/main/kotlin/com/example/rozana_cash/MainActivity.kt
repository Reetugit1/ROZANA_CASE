package com.example.rozana_cash

import android.content.Intent
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import android.app.Activity

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.rozana_cash/upi_payment"
    private val UPI_PAYMENT_REQUEST_CODE = 1001
    private var methodChannel: MethodChannel? = null
    private var pendingResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        methodChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
        methodChannel?.setMethodCallHandler { call, result ->
            when (call.method) {
                "launchUPI" -> {
                    val upiUrl = call.argument<String>("url")
                    if (upiUrl != null) {
                        launchUPIIntent(upiUrl, result)
                    } else {
                        result.error("INVALID_URL", "UPI URL is null", null)
                    }
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }

    private fun launchUPIIntent(upiUrl: String, result: MethodChannel.Result) {
        try {
            val intent = Intent(Intent.ACTION_VIEW)
            intent.data = android.net.Uri.parse(upiUrl)

            // Store the result to call back later
            pendingResult = result

            // Launch UPI app for result
            startActivityForResult(intent, UPI_PAYMENT_REQUEST_CODE)
        } catch (e: Exception) {
            result.error("UPI_ERROR", "Failed to launch UPI: ${e.message}", null)
            pendingResult = null
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)

        if (requestCode == UPI_PAYMENT_REQUEST_CODE) {
            val response = data?.getStringExtra("response") ?: ""
            val status = data?.getStringExtra("Status") ?: ""

            val paymentData = HashMap<String, Any>()

            // Parse UPI response
            when (resultCode) {
                Activity.RESULT_OK -> {
                    // Payment successful or user action completed
                    if (response.isNotEmpty()) {
                        parseUPIResponse(response, paymentData)
                    } else {
                        paymentData["status"] = status.lowercase()
                        paymentData["message"] = "Payment initiated"
                    }
                }
                Activity.RESULT_CANCELED -> {
                    // User cancelled the payment
                    paymentData["status"] = "cancelled"
                    paymentData["message"] = "Payment cancelled by user"
                }
                else -> {
                    // Payment failed
                    paymentData["status"] = "failed"
                    paymentData["message"] = "Payment failed"
                }
            }

            // Send result back to Flutter
            pendingResult?.success(paymentData)
            pendingResult = null

            // Also send via event channel for app resume scenarios
            methodChannel?.invokeMethod("onPaymentResult", paymentData)
        }
    }

    private fun parseUPIResponse(response: String, paymentData: HashMap<String, Any>) {
        try {
            val pairs = response.split("&")
            for (pair in pairs) {
                val keyValue = pair.split("=")
                if (keyValue.size >= 2) {
                    val key = keyValue[0].lowercase()
                    val value = keyValue[1]

                    when (key) {
                        "status" -> paymentData["status"] = value.lowercase()
                        "txnid", "transactionid", "txnref" -> paymentData["transactionId"] = value
                        "responsecode" -> paymentData["responseCode"] = value
                        "approvalrefno" -> paymentData["approvalRef"] = value
                        "txnamount" -> paymentData["amount"] = value
                    }
                }
            }

            // If status not found, try to infer from response
            if (!paymentData.containsKey("status")) {
                paymentData["status"] = if (response.contains("success", ignoreCase = true)) {
                    "success"
                } else if (response.contains("fail", ignoreCase = true)) {
                    "failed"
                } else {
                    "pending"
                }
            }

            paymentData["rawResponse"] = response
        } catch (e: Exception) {
            paymentData["status"] = "error"
            paymentData["message"] = "Failed to parse response: ${e.message}"
            paymentData["rawResponse"] = response
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        // Handle deep link callbacks if UPI app returns via deep link
        intent.data?.let { uri ->
            val paymentData = HashMap<String, Any>()
            paymentData["status"] = uri.getQueryParameter("status")?.lowercase() ?: "unknown"
            paymentData["transactionId"] = uri.getQueryParameter("txnId") ?: ""

            methodChannel?.invokeMethod("onPaymentResult", paymentData)
        }
    }
}
