import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../resources/constants/constants.dart';
import '../resources/encrypt/encrypt.dart';
import 'dashboard.dart';

class ScannerController extends GetxController{
  final DashboardController dashController = Get.put(DashboardController());
  Future<Map<String, dynamic>> scannerVerification({
    required String value,
  }) async {
    Map<String, dynamic> sessionData = {
      'ticket_signature':value,
      'office_id': dashController.officeId,
    };
    print("SessionData$sessionData");
    try {
      final url = Uri.parse(scannerVerify);
      String encryptedData = EncryptionHelper.encryptData(
          sessionData, sessionKey, sessionIV);
      var response = await http.post(url, body: {
        "encrypted_data": encryptedData,
      });
      print("Encrypted datass:$encryptedData");
      if (response.statusCode == 200) {
        final responseJson = jsonDecode(response.body);
        print("ResponseJson$responseJson");
        final decryptedResponse = EncryptionHelper.decryptData(
          responseJson['data'], sessionKey, sessionIV,
        );
        final parsedDecryptedResponse = jsonDecode(decryptedResponse);
        print('Ticket API responsesssssssssssssssssss: $parsedDecryptedResponse');
        return parsedDecryptedResponse;
      } else {
        throw Exception("Failed to fetch tickets details: ${response.body}");
      }
    } catch (e) {
      throw Exception("Error occurred while fetching tickets details: $e");
    }
  }
}