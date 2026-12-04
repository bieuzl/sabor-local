// Automatic FlutterFlow imports
import '/flutter_flow/ff_builtin_enums.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/custom_code/actions/index.dart'; // Imports other custom actions
import '/flutter_flow/custom_functions.dart'; // Imports custom functions
import 'package:flutter/material.dart' hide RepeatMode;
// Begin custom action code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

import '/services/entrega_calculator.dart';

Future<void> adicionarEnderecoAppState(
  BuildContext context,
  String? cep,
  String? rua,
  String? numero,
  String? bairro,
  String? complemento,
  String? referencia, {
  String? cidade,
  String? estado,
}) async {
  final appState = FFAppState();
  final anteriores = appState.enderecosSalvos
      .whereType<Map>()
      .map((e) => {...Map<String, dynamic>.from(e), 'padrao': false})
      .toList();
  final cepLimpo = (cep ?? '').replaceAll(RegExp(r'\D'), '');
  final cepFormatado = cepLimpo.length == 8
      ? '${cepLimpo.substring(0, 5)}-${cepLimpo.substring(5)}'
      : (cep ?? '').trim();
  final ruaLimpa = (rua ?? '').trim();
  final numeroLimpo = (numero ?? '').trim();
  final bairroLimpo = (bairro ?? '').trim();
  final cidadeLimpa = (cidade ?? '').trim();
  final ufLimpa = (estado ?? '').trim().toUpperCase();
  final novo = <String, dynamic>{
    'rua': ruaLimpa,
    'logradouro': ruaLimpa,
    'numero': numeroLimpo.isEmpty ? 'S/N' : numeroLimpo,
    'bairro': bairroLimpo,
    'cidade': cidadeLimpa,
    'uf': ufLimpa,
    'estado': ufLimpa,
    'cep': cepFormatado,
    'complemento': (complemento ?? '').trim(),
    'referencia': (referencia ?? '').trim(),
    'padrao': true,
  };
  final sigNovo =
      '${ruaLimpa.toLowerCase()}|${novo['numero'].toString().toLowerCase()}|$cepLimpo';
  final filtrados = anteriores.where((e) {
    final r = (e['rua'] ?? e['logradouro'] ?? '').toString().trim().toLowerCase();
    final n = (e['numero'] ?? '').toString().trim().toLowerCase();
    final c = (e['cep'] ?? '').toString().replaceAll(RegExp(r'\D'), '');
    return '$r|$n|$c' != sigNovo;
  }).toList();
  appState.update(() {
    appState.enderecosSalvos = [novo, ...filtrados];
  });
  await persistirEnderecosAppState();
  EntregaCalculator.calcularParaEnderecoAtivo(forcar: true);
  enviarEnderecoParaServidor(novo);
}
