import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'app/bindings/printer_binding.dart';
import 'app/pages/printer_page.dart';

void main() {
  runApp(GetMaterialApp(
    initialBinding: PrinterBinding(),
    home: PrinterPage(),
  ));
}