import 'dart:convert';
import 'dart:math';
import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;
import '../services/SharedPref.dart';

Future<String> sendOtp(String email) async {
  try {
    print("Sending OTP to email: $email ");

    final response = await http.post(
      Uri.parse('https://rozana.gauravsamman.in/api/v1/auth/send-email-otp'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({"email": email, "role": "user"}),
    );

    print("Response status: ${response.statusCode}");
    print("Response body: ${response.body}");

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return "sucess"; //data['otp'].toString(); // or return "success"
    } else {
      return 'error';
    }
  } catch (e) {
    print("Error in sendOtp: $e");
    return 'error';
  }
}

Future<Map<String, dynamic>> verifyOtp(String otp) async {
  final url = Uri.parse(
    'https://rozana.gauravsamman.in/api/v1/auth/verify-email-otp',
  );

  try {
    final response = await http.post(
      url,
      headers: {
        'accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({"otp": otp}),
    );

    print("Status Code: ${response.statusCode}");
    print("Response Body: ${response.body}");

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      // ✅ Save token
      if (data['access_token'] != null) {
        await SharedPrefHelper.setString("authToken", data['access_token']);
      }

      // ✅ Return full response (message + user + token)
      return data;
    } else {
      final data = jsonDecode(response.body);
      return {
        "error": true,
        "message": data['detail'] ?? "Invalid or expired OTP",
      };
    }
  } catch (e) {
    return {"error": true, "message": "error: $e"};
  }
}

Future<void> createTransaction(
  String type,
  double amount,
  String tranId, {
  String? token,
}) async {
  try {
    token ??= SharedPrefHelper.getString('authToken');

    if (token == null) {
      print("Error: No token found for createTransaction");
      return;
    }

    final response = await http.post(
      Uri.parse(
        'https://rozana.gauravsamman.in/api/v1/user/create_transaction',
      ),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(<String, dynamic>{
        "type": type,
        "amount": amount,
        "reference_id": "ref_${DateTime.now().millisecondsSinceEpoch}",
        "transaction_id": tranId,
      }),
    );

    print("Response status: ${response.statusCode}");
    print("Response body of create tran: ${response.body}");

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      print("Parsed data: $data");
    } else {
      throw Exception('Failed to create transaction');
    }
  } catch (e) {
    print("error in create transaction: - $e");
  }
}

// Signup API
Future<Map<String, dynamic>> signUp({
  required String email,
  required String name,
  required String password,
  required String mobile,
}) async {
  final url = Uri.parse(
    'https://rozana.gauravsamman.in/api/v1/auth/signup',
  ); // check endpoint

  try {
    final response = await http.post(
      url,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        "email": email,
        "name": name,
        "password": password,
        "mobile_number": mobile, // ✅ added
      }),
    );

    print("Status Code: ${response.statusCode}");
    print("Response Body: ${response.body}");

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Failed: ${response.body}");
    }
  } catch (e) {
    throw Exception("Error: $e");
  }
}

Future<Map<String, dynamic>> signIn({
  required String email,
  required String password,
}) async {
  final url = Uri.parse('https://rozana.gauravsamman.in/api/v1/auth/signin');
  final response = await http.post(
    url,
    headers: {'accept': 'application/json', 'Content-Type': 'application/json'},
    body: jsonEncode({"email": email, "password": password}),
  );
  print("Status Code: ${response.statusCode}");
  print("Response Body: ${response.body}");
  if (response.statusCode == 200 || response.statusCode == 201) {
    return jsonDecode(response.body); // contains token or user info
  } else {
    throw Exception("Signin failed: ${response.body}");
  }
}

Future<String> getUpiId() async {
  try {
    final response = await http.get(
      Uri.parse('https://rozana.gauravsamman.in/api/v1/admin/upi_id'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );

    print("Response status: get upi id ${response.statusCode}");
    print("Response body: ${response.body}");

    if (response.statusCode == 200) {
      // If the server did return a 200 OK response,
      // then parse the JSON.
      final data = jsonDecode(response.body);

      print("Parsed data: $data");
      return data['data']['upi_id'];
    } else {
      // If the server did not return a 200 OK response,
      // then throw an exception.
      return 'error';
      throw Exception('Failed to load posts');
    }
  } catch (e) {
    print("error in get upi id api: - $e");
    return 'error';
  }
}

Future<Map<String, dynamic>> updateProfile({
  required String email,
  required String password,
}) async {
  final url = Uri.parse(
    'https://newkhelo.dinahub.live/api/v1/admin/update-profile',
  );
  try {
    final response = await http.patch(
      url,
      headers: {
        'accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({"email": email, "password": password}),
    );

    print("Status Code: ${response.statusCode}");
    print("Response Body: ${response.body}");

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body); // ✅ success response
    } else {
      throw Exception("Failed to update profile: ${response.body}");
    }
  } catch (e) {
    throw Exception("Error: $e");
  }
}

Future<Map<String, dynamic>> withdrawRequest({
  required int amount,
  required String paymentMethod,
  required String upiId,
  required String token, // JWT token from login
}) async {
  final url = Uri.parse(
    'https://rozana.gauravsamman.in/api/v1/withdraw/request',
  );

  try {
    final response = await http.post(
      url,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token', // ✅ attach token
      },
      body: jsonEncode({
        "amount": amount,
        "payment_method": paymentMethod,
        "upi_id": upiId,
      }),
    );

    print("Status Code: ${response.statusCode}");
    print("Response Body: ${response.body}");

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Withdraw failed: ${response.body}");
    }
  } catch (e) {
    throw Exception("Error: $e");
  }
}

Future<Map<String, dynamic>> playSpin(String token) async {
  final response = await http.post(
    Uri.parse("https://rozana.gauravsamman.in/api/v1/spin/play"),
    headers: {"Authorization": "Bearer $token", "accept": "application/json"},
    body: {}, // agar body empty hai to {} bhejo
  );

  if (response.statusCode == 200) {
    return jsonDecode(response.body);
  } else {
    throw Exception("Spin API failed: ${response.body}");
  }
}

Future<List<Map<String, dynamic>>> getRechargePacks() async {
  final url = Uri.parse(
    "https://rozana.gauravsamman.in/api/v1/recharge/get-recharge-packs?active_only=true",
  );

  final response = await http.get(url, headers: {"accept": "application/json"});

  if (response.statusCode == 200) {
    final decoded = jsonDecode(response.body);
    return List<Map<String, dynamic>>.from(decoded['data']);
  } else {
    throw Exception("Failed to load recharge packs: ${response.body}");
  }
}

Future<Map<String, dynamic>> initRecharge(String packId, String token) async {
  final url = Uri.parse("https://rozana.gauravsamman.in/api/v1/recharge/init");

  final response = await http.post(
    url,
    headers: {
      "accept": "application/json",
      "Content-Type": "application/json",
      "Authorization": "Bearer $token", // agar token required hai
    },
    body: jsonEncode({"pack_id": packId}),
  );

  if (response.statusCode == 200) {
    return jsonDecode(response.body) as Map<String, dynamic>;
  } else {
    throw Exception("Recharge init failed: ${response.body}");
  }
}

Future<Map<String, dynamic>> getWalletBalance(String token) async {
  final response = await http.get(
    Uri.parse("https://rozana.gauravsamman.in/api/v1/withdraw/wallet/balance"),
    headers: {"Authorization": "Bearer $token", "accept": "application/json"},
  );

  if (response.statusCode == 200) {
    return jsonDecode(response.body);
  } else {
    throw Exception("Wallet API failed: ${response.body}");
  }
}
