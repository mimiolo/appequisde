import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:qr_flutter/qr_flutter.dart';
import '../theme/app_theme.dart';

class TwoFactorScreen extends StatefulWidget {
  final String correo;
  const TwoFactorScreen({super.key, required this.correo});
  @override
  State<TwoFactorScreen> createState() => _TwoFactorScreenState();
}

class _TwoFactorScreenState extends State<TwoFactorScreen> {
  String? _secret;
  String? _qrData;
  final _codigoCtrl = TextEditingController();
  bool _cargando = true;

  // ⚡ TU URL DE RAILWAY
  static const String railwayUrl = 'https://backend-puntored-production.up.railway.app';

  @override
  void initState() {
    super.initState();
    _generarQR();
  }

  Future<void> _generarQR() async {
    try {
      final resp = await http.get(Uri.parse('$railwayUrl/api/2fa/generar?correo=${widget.correo}'));
      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body);
        if (mounted) {
          setState(() {
            _secret = data['secret'];
            _qrData = data['qr'];
            _cargando = false;
          });
        }
      } else {
        if (mounted) setState(() => _cargando = false);
      }
    } catch (e) {
      print('Error QR: $e');
      if (mounted) setState(() => _cargando = false);
    }
  }

  Future<void> _validar() async {
    if (_codigoCtrl.text.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ingresa 6 dígitos'), backgroundColor: Colors.orange));
      return;
    }
    
    setState(() => _cargando = true);

    try {
      final resp = await http.post(
        Uri.parse('$railwayUrl/api/2fa/validar'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'secret': _secret, 'token': _codigoCtrl.text}),
      );
      
      final data = jsonDecode(resp.body);
      if (!mounted) return;

      if (data['valido'] == true) {
        Navigator.pop(context, true);
      } else {
        setState(() => _cargando = false);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Código incorrecto o expirado'), backgroundColor: Colors.red));
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _cargando = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Google Authenticator'), backgroundColor: AppColores.primaryDark, foregroundColor: Colors.white),
      body: _cargando 
        ? const Center(child: CircularProgressIndicator())
        : _qrData == null 
          ? const Center(child: Text('Error al cargar QR. Verifica tu servidor de Railway.'))
          : Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Icon(Icons.security, size: 60, color: AppColores.primary),
                const SizedBox(height: 16),
                const Text('Escanea este código con Google Authenticator:', textAlign: TextAlign.center, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade300)),
                  child: Image.network(_qrData!, width: 200, height: 200),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _codigoCtrl,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 24, letterSpacing: 8),
                  maxLength: 6,
                  decoration: const InputDecoration(labelText: 'Código de 6 dígitos', border: OutlineInputBorder(), counterText: ''),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: AppColores.primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                    onPressed: _cargando ? null : _validar, 
                    child: const Text('VALIDAR CÓDIGO', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
    );
  }
}