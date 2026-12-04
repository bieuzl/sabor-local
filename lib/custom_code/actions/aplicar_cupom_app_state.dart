// Automatic FlutterFlow imports
import '/flutter_flow/ff_builtin_enums.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/custom_code/actions/index.dart'; // Imports other custom actions
import '/flutter_flow/custom_functions.dart'; // Imports custom functions
import 'package:flutter/material.dart' hide RepeatMode;
// Begin custom action code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

Future<void> aplicarCupomAppState(
  BuildContext context,
  String codigo,
  double percentual,
) async {
  final estado = FFAppState();
  final codigoLimpo = codigo.trim().toUpperCase();
  if (codigoLimpo == 'BEMVINDO50' && estado.jaFezPrimeiraCompra) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF8B3E1D),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          content: const Text(
            'Cupom válido apenas para a primeira compra',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
          ),
        ),
      );
    return;
  }
  final jaUsado = estado.cuponsUtilizados
      .map((c) => c.trim().toUpperCase())
      .contains(codigoLimpo);
  if (jaUsado) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF8B3E1D),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          content: Text(
            'O cupom $codigoLimpo já foi utilizado em um pedido anterior.',
            style: const TextStyle(color: Colors.white),
          ),
        ),
      );
    return;
  }
  estado.update(() {
    estado.cupomCodigo = codigoLimpo;
    estado.cupomPercentual = percentual;
  });
}
