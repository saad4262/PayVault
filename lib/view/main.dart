import 'package:flutter/material.dart';
import 'package:get/get_navigation/get_navigation.dart';
import 'package:payvault/view/splash_screen.dart';
import 'package:payvault/view/visacart.dart';


void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Flutter Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      initialRoute: '/splash',
      getPages: [
        GetPage(name: '/splash', page: () => PaymentSplashScreen()),
        GetPage(name: '/home', page: () => VisaCardScreen()),
      ],
    );
  }
}
