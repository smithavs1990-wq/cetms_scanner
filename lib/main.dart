import 'dart:convert';

import 'package:cetms_scanner/resources/routes/route_names.dart';
import 'package:cetms_scanner/views/splash_screen.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get_navigation/src/root/get_material_app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  runApp(const MyApp());
}
Uint8List generateSecureKey() {
  const String passphrase = "cdtiarchaeology123456789";
  return Uint8List.fromList(sha256.convert(utf8.encode(passphrase)).bytes);
}
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return
      GetMaterialApp(
        debugShowCheckedModeBanner: false,
        locale: const Locale('en', 'US'),
        theme: ThemeData(
          primarySwatch: Colors.blue,
        ),
        home:
        //  ScreenScannerPage(),
        //PublicationSalePage(),
        const ScreenSplash(),
        title: 'Department',
        builder: (context, widget) {
          return MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(1.0)),
            child: widget!,
          );
        },
        getPages: AppRoutes.appRoutes(),
      );
  }

}