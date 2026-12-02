import 'package:flutter/material.dart';

import '../services/paypal_service.dart';
import '../services/punto_red_pago_service.dart';
import '../models/punto_red_transaccion.dart';
import 'punto_red_ticket_screen.dart';
import 'login_screen.dart';

import 'package:flutter/foundation.dart' show kIsWeb;

// ⚡ Variable global para guardar el producto antes de ir a PayPal
class PaymentData {
  static dynamic producto;
  static String identificador = '';
  static double? saldo;
}

class PayPalReturnScreen extends StatefulWidget {
  final Uri uri;
  const PayPalReturnScreen({super.key, required this.uri});
  @override
  State<PayPalReturnScreen> createState() => _PayPalReturnScreenState();
}

class _PayPalReturnScreenState extends State<PayPalReturnScreen> {
  String _mensaje = 'Procesando pago de PayPal...';

  @override
  void initState() {
    super.initState();
    _procesarRetorno();
  }

  Future<void> _procesarRetorno() async {
    final orderId = widget.uri.queryParameters['token'];

    if (orderId == null) {
      setState(() => _mensaje = 'Error: No se recibió el token de PayPal.');
      return;
    }

    try {
      // 1. Capturamos la orden
      final capturado = await PayPalService.capturarOrden(orderId);
      if (!capturado) throw Exception('El pago no se pudo capturar.');

      if (PaymentData.producto == null)
        throw Exception('No hay datos del producto.');

      // 2. Mandamos a Punto Red
      final tx = await PuntoRedPagoService.sendTx(
        producto: PaymentData.producto,
        identificador: PaymentData.identificador,
      );

      if (!mounted) return;

      // 3. Mostrar Ticket
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => PuntoRedTicketScreen(
            tx: tx,
            servicio: PaymentData.producto.servicio,
            producto: PaymentData.producto.producto,
            telefono: PaymentData.identificador,
            saldoPayPal: PaymentData.saldo,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _mensaje = 'Error al procesar el pago: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_mensaje.contains('Error'))
              const Icon(Icons.error_outline, color: Colors.red, size: 80)
            else
              const CircularProgressIndicator(),
            const SizedBox(height: 20),
            Text(
              _mensaje,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
            if (_mensaje.contains('Error')) ...[
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                ),
                child: const Text('Volver al inicio'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
