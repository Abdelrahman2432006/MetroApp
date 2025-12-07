import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:metro/controllers/home_controller.dart';
import 'package:metro/views/home_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Metro App',
      theme: ThemeData(primarySwatch: Colors.blue),
      initialBinding: BindingsBuilder(() {
        Get.lazyPut<HomeController>(() => HomeController());
      }),
      home: const HomeScreen(),
    );
  }
}
