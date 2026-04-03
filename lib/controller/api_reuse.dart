

import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import '../resources/constants/constants.dart';
import '../resources/encrypt/encrypt.dart';

var sessionkey = sessionKey;
var sessioniv = sessionIV;
const FlutterSecureStorage secureStorage = FlutterSecureStorage();
var parsedData;
var govnMal;

Future<Map<String, dynamic>> callApi({
  required String apiUrl,
  required Map<String, dynamic> sessionData,
}) async {
  String encryptedData = EncryptionHelper.encryptData(sessionData, sessionKey, sessionIV);
  final response = await http.post(
    Uri.parse(apiUrl),
    body: {
      'encrypted_data': encryptedData,
    },
  );
  print("Encrypt$encryptedData");
  if (response.statusCode == 200) {
    final responseJson = jsonDecode(response.body);
    final decryptedData = EncryptionHelper.decryptData(responseJson['data'], sessionKey, sessionIV);
    final Map<String, dynamic> data = jsonDecode(decryptedData);
    print("Decrypted data:$data");
    return jsonDecode(decryptedData);
  } else {
    throw Exception("Failed API call: ${response.body}");
  }
}



