import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // ⚡ Para copiar al portapapeles

import '../models/punto_red_transaccion.dart';
import 'login_screen.dart';

class PuntoRedTicketScreen extends StatelessWidget {
  final PuntoRedTransaccion tx;
  final String servicio;
  final String producto;
  final String telefono;
  final double? saldoPayPal;

  const PuntoRedTicketScreen({
    super.key,
    required this.tx,
    required this.servicio,
    required this.producto,
    required this.telefono,
    this.saldoPayPal,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Row(
              children: [
                Icon(Icons.payment, color: Colors.blue, size: 28),
                SizedBox(width: 8),
                Text(
                  'GPago',
                  style: TextStyle(
                    color: Colors.black87,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
              ],
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              },
              child: const Text(
                'Cerrar sesión',
                style: TextStyle(color: Colors.blue),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.white,
        elevation: 1,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. DATOS DEL RECIBO
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      _filaRecibo('Importe', tx.montoFormateado),
                      const SizedBox(height: 10),
                      _filaRecibo('Estado', 'Pagada', isBold: true),
                      const SizedBox(height: 10),
                      // ⚡ AQUÍ SE MUESTRA EL TELÉFONO O REFERENCIA
                      _filaRecibo('Referencia', telefono),
                      const SizedBox(height: 10),
                      _filaRecibo('Referencia interna (UPC)', tx.idTx),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),

                // 2. LÍNEA PUNTEADA
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: List.generate(
                      150,
                      (index) => Expanded(
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          height: 1,
                          color: Colors.grey.shade400,
                        ),
                      ),
                    ),
                  ),
                ),

                // 3. LEYENDA DEL PRODUCTO
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Leyenda del producto',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        tx.legend.isNotEmpty ? tx.legend : 'Para cualquier duda o aclaración con tu pago, conserva tu comprobante.',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade700,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),

                // 4. AVISO DE CORREO
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline,
                        size: 18,
                        color: Colors.grey.shade600,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'También te enviamos tu ticket a tu correo electrónico. Puede tardar unos minutos en llegar; si no lo ves, revisa tu carpeta de spam.',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // 5. BOTONES
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Colors.blue),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                          ),
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: tx.idTx));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Folio copiado al portapapeles'),
                              ),
                            );
                          },
                          icon: const Icon(
                            Icons.copy,
                            color: Colors.blue,
                            size: 20,
                          ),
                          label: const Text(
                            'Copiar folio',
                            style: TextStyle(color: Colors.blue, fontSize: 16),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Colors.blue),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                          ),
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Función de PDF no disponible en demo.',
                                ),
                              ),
                            );
                          },
                          icon: const Icon(
                            Icons.print,
                            color: Colors.blue,
                            size: 20,
                          ),
                          label: const Text(
                            'Imprimir o guardar PDF',
                            style: TextStyle(color: Colors.blue, fontSize: 16),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),

                // 6. DETALLES EXTRA (Ocultos visualmente para que se vea igual a la foto, pero con datos de respaldo)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  child: Column(
                    children: [
                      _filaRecibo('Servicio', servicio),
                      _filaRecibo('Producto', producto),
                      _filaRecibo('Fecha', tx.fecha),
                      _filaRecibo('Autorización', tx.numAutorizacion),
                      if (saldoPayPal != null)
                        _filaRecibo(
                          'Saldo PayPal',
                          '\$${saldoPayPal!.toStringAsFixed(2)}',
                        ),
                    ],
                  ),
                ),

                // 7. REGRESAR
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF7451A8),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () {
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(
                            builder: (_) => const LoginScreen(),
                          ),
                          (route) => false,
                        );
                      },
                      child: const Text(
                        'VOLVER AL CATÁLOGO',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Widget para las filas tipo recibo
  Widget _filaRecibo(String label, String valor, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
        ),
        Expanded(
          child: Text(
            valor,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
              color: Colors.black87,
            ),
          ),
        ),
      ],
    );
  }
}
