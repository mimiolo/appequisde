import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

import 'screens/login_screen.dart';
import 'screens/paypal_return_screen.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }

  final prefs = await SharedPreferences.getInstance();
  final modoOscuro = prefs.getBool('modoOscuro') ?? false;

  // ⚡ Revisamos si venimos de PayPal
  final uri = Uri.base;
  final isPayPalReturn = kIsWeb && uri.path == '/paypal-return';

  runApp(
    MyApp(
      modoOscuroInicial: modoOscuro,
      isPayPalReturn: isPayPalReturn,
      uri: isPayPalReturn ? uri : null,
    ),
  );
}

class MyApp extends StatefulWidget {
  final bool modoOscuroInicial;
  final bool isPayPalReturn;
  final Uri? uri;

  const MyApp({
    super.key,
    required this.modoOscuroInicial,
    this.isPayPalReturn = false,
    this.uri,
  });

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Seguridad App',
      debugShowCheckedModeBanner: false,
      theme: AppTema.light,
      darkTheme: AppTema.dark,
      themeMode: widget.modoOscuroInicial ? ThemeMode.dark : ThemeMode.light,
      // ⚡ Si venimos de PayPal, mostramos esa pantalla, si no, el Login
      home: widget.isPayPalReturn
          ? PayPalReturnScreen(uri: widget.uri!)
          : const LoginScreen(),
    );
  }
}
