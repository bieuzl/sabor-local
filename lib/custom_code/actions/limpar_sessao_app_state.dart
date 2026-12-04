// Automatic FlutterFlow imports
import '/flutter_flow/ff_builtin_enums.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/custom_code/actions/index.dart'; // Imports other custom actions
import '/flutter_flow/custom_functions.dart'; // Imports custom functions
import 'package:flutter/material.dart' hide RepeatMode;
// Begin custom action code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

import '/services/perfil_usuario_service.dart';

Future<void> limparSessaoAppState(
  BuildContext context,
  bool? limparDadosUsuario,
) async {
  final estado = FFAppState();
  estado.update(() {
    estado.enderecosSalvos = [];
    estado.cartoesSalvos = [];
    estado.carrinhoItens = [];
    estado.cupomCodigo = '';
    estado.cupomPercentual = 0.0;
    estado.cuponsUtilizados = [];
    estado.pedidosUsuario = [];
    estado.limparPedidoAtivo();
    if (limparDadosUsuario == true) {
      estado.usuarioId = 0;
      estado.usuarioNome = '';
      estado.usuarioEmail = '';
      estado.usuarioTelefone = '';
      estado.usuarioFotoUrl = '';
      estado.jaFezPrimeiraCompra = false;
      PerfilUsuarioService.resetarCacheSessao();
    }
  });
}
