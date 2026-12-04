// Automatic FlutterFlow imports
import '/flutter_flow/ff_builtin_enums.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/custom_code/actions/index.dart'; // Imports other custom actions
import '/flutter_flow/custom_functions.dart'; // Imports custom functions
import 'package:flutter/material.dart' hide RepeatMode;
// Begin custom action code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

Future<void> salvarDadosUsuarioAppState(
  BuildContext context,
  String? nome,
  String? email,
  String? telefone,
) async {
  final estado = FFAppState();
  final novoEmail = (email ?? '').trim();
  final emailAnterior = estado.usuarioEmail.trim();
  final trocouConta = emailAnterior.isNotEmpty &&
      novoEmail.isNotEmpty &&
      emailAnterior.toLowerCase() != novoEmail.toLowerCase();

  estado.update(() {
    if (trocouConta) {
      estado.enderecosSalvos = [];
      estado.cartoesSalvos = [];
      estado.carrinhoItens = [];
      estado.cupomCodigo = '';
      estado.cupomPercentual = 0.0;
      estado.cuponsUtilizados = [];
      estado.pedidosUsuario = [];
      estado.usuarioNome = '';
      estado.usuarioTelefone = '';
    }
    if (nome != null && !FFAppState.ehNomePlaceholder(nome)) {
      estado.usuarioNome = nome.trim();
    }
    if (novoEmail.isNotEmpty) {
      estado.usuarioEmail = novoEmail;
    }
    if (telefone != null &&
        telefone.trim().isNotEmpty &&
        telefone.trim().toLowerCase() != 'null') {
      estado.usuarioTelefone = telefone.trim();
    }
  });
}
