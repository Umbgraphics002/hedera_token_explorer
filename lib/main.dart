import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'app.dart';

Future<void> main() async {
  print("API_URL loaded: ${dotenv.env['API_URL']}");
  await dotenv.load(fileName: ".env");
  runApp(const HederaApp());
}
