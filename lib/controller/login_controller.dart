
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';

import '../model/login_details/login_details.dart';
import '../resources/constants/constants.dart';
import '../resources/widgets/validators.dart';
import 'api_reuse.dart';

class LoginController extends GetxController {
  final FlutterSecureStorage secureStorage = const FlutterSecureStorage();
  bool isExpanded1 = false;
  bool isExpanded2 = false;
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController idProofController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  var obscureText = true.obs;
  var isLoading = false.obs;
  var autoValidateMode = AutovalidateMode.disabled.obs;
  RxList<States> stateList = <States>[].obs;
  RxString selectedState = ''.obs;
  var isLoadings = true.obs;
  var states = <dynamic>[].obs;
  var email = ''.obs;
  var password = ''.obs;
  var sessionkey = sessionKey;
  var sessioniv = sessionIV;
  var isLoading1 = true.obs;
  void setEmail(String value) {
    email.value = value;
  }
  void setPassword(String value) {
    password.value = value;
  }
  @override
  void onInit() {
    super.onInit();
  }
  void togglePasswordVisibility() {
    obscureText.value = !obscureText.value;
  }
  Future<void> login() async {
    autoValidateMode.value = AutovalidateMode.onUserInteraction;
    final usernameError = FormValidators.validateUsername(emailController.text);
    final passwordError = FormValidators.validatePassword(passwordController.text);
    if (usernameError != null) {
      Get.snackbar("Invalid Username", usernameError);
      return;
    }
    if (passwordError != null) {
      Get.snackbar("Invalid Password", passwordError);
      return;
    }
    isLoading.value = true;
    try {
      final result = await authenticateUser(
        emailController.text.trim(),
        passwordController.text.trim(),
      );
      isLoading.value = false;
      if (result['status'] == 1) {
        await secureStorage.write(key: 'email', value: emailController.text);
        await secureStorage.write(key: 'password', value: passwordController.text);
        LoginDetails loginDetails = LoginDetails.fromJson(result);
        email.value = emailController.text;
        password.value = passwordController.text;
        isLoadings.value = true;
        stateList.assignAll(loginDetails.data?.states ?? []);
        if (stateList.isNotEmpty) {
          selectedState.value = stateList.first.stateName ?? '';
        }
        isLoadings.value = false;
        Get.offAllNamed('/dashboard_view', arguments: {
          'name': loginDetails.data?.name,
          'office': loginDetails.data?.officeName,
          'role': loginDetails.data?.roleName,
          'officeId': loginDetails.data?.officeId,
          'states': loginDetails.data?.states ?? [],
          'districts': loginDetails.data?.districts ?? [],

        });
        Get.snackbar("Success", result['message'].toString());
      } else {
        Get.snackbar("Error", result['message'] ?? 'Login failed');
      }
    } catch (e) {
      isLoading.value = false;
      isLoadings.value = false;
      Get.snackbar("Error", e.toString());
    }
  }
  Future<Map<String, dynamic>> authenticateUser( String email, String password) async {
    Map<String, dynamic> sessionData;
    sessionData = {
      'username': email,
      'password': password,
    };
    return await callApi(apiUrl: loginUrl, sessionData: sessionData);
  }
}

