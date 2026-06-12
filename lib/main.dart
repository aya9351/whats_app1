import 'package:flutter/material.dart';
import 'package:whats_app_clone/whats_app_home.dart';

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: WhatsAppHome(), // تشغيل الشاشة الرئيسية تلقائياً عند فتح التطبيق
  ));
}
