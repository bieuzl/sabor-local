// Automatic FlutterFlow imports
import '/flutter_flow/ff_builtin_enums.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/custom_code/actions/index.dart'; // Imports other custom actions
import '/flutter_flow/custom_functions.dart'; // Imports custom functions
import 'package:flutter/material.dart' hide RepeatMode;
// Begin custom action code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '/auth/custom_auth/auth_util.dart';
import '/backend/api_requests/api_calls.dart';
import '/services/entrega_calculator.dart';

Future<void>? _syncEnderecoEmAndamento;
bool _historicoPedidosSincronizadoSessao = false;

Future<void> _sincronizarStatusPrimeiraCompra(String token) async {
  final estado = FFAppState();
  if (estado.jaFezPrimeiraCompra) return;
  if (_historicoPedidosSincronizadoSessao && token.isEmpty) return;
  if (token.isEmpty) return;
  _historicoPedidosSincronizadoSessao = true;
  try {
    final uri =
        Uri.parse('https://x8ki-letl-twmt.n7.xano.io/api:LhnJd77U/pedidos');
    final resp = await http.get(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    ).timeout(const Duration(seconds: 10));
    if (resp.statusCode >= 200 && resp.statusCode < 300) {
      final decoded = jsonDecode(resp.body);
      List<dynamic> lista = const [];
      if (decoded is Map) {
        final ped = decoded['pedidos'];
        if (ped is List) {
          lista = ped;
        } else if (ped is Map && ped['items'] is List) {
          lista = ped['items'] as List;
        } else if (decoded['items'] is List) {
          lista = decoded['items'] as List;
        }
      } else if (decoded is List) {
        lista = decoded;
      }
      if (lista.isNotEmpty) {
        estado.jaFezPrimeiraCompra = true;
      }
    }
  } catch (_) {}
}

String _chaveCacheEnderecos(FFAppState estado) {
  final uid = currentUserUid.trim();
  final email = estado.usuarioEmail.trim().toLowerCase();
  final ident = uid.isNotEmpty ? 'uid_$uid' : (email.isNotEmpty ? 'em_$email' : 'anon');
  return 'sm_enderecos_salvos_$ident';
}

String _formatarCep(String raw) {
  final dig = raw.replaceAll(RegExp(r'\D'), '');
  if (dig.length == 8) {
    return '${dig.substring(0, 5)}-${dig.substring(5)}';
  }
  return raw.trim();
}

Map<String, dynamic>? _normalizarEnderecoMapa(dynamic raw) {
  if (raw is! Map) return null;
  final mapa = Map<String, dynamic>.from(raw);

  final endObj = mapa['endereco'] is Map
      ? Map<String, dynamic>.from(mapa['endereco'] as Map)
      : (mapa['address'] is Map
          ? Map<String, dynamic>.from(mapa['address'] as Map)
          : mapa);
  final cepObj = mapa['cep'] is Map
      ? Map<String, dynamic>.from(mapa['cep'] as Map)
      : (endObj['cep'] is Map
          ? Map<String, dynamic>.from(endObj['cep'] as Map)
          : const <String, dynamic>{});

  final rua = (endObj['logradouro'] ??
          endObj['rua'] ??
          endObj['street'] ??
          (endObj['endereco'] is String ? endObj['endereco'] : null) ??
          mapa['logradouro'] ??
          mapa['rua'] ??
          (mapa['endereco'] is String ? mapa['endereco'] : null) ??
          '')
      .toString()
      .trim();
  if (rua.isEmpty || rua.toLowerCase() == 'null') return null;

  final numeroRaw =
      (endObj['numero'] ?? endObj['number'] ?? mapa['numero'] ?? '')
          .toString()
          .trim();
  final bairro = (endObj['bairro'] ??
          endObj['neighborhood'] ??
          cepObj['bairro'] ??
          mapa['bairro'] ??
          '')
      .toString()
      .trim();
  final cidade = (cepObj['cidade'] ??
          cepObj['localidade'] ??
          endObj['cidade'] ??
          endObj['localidade'] ??
          mapa['cidade'] ??
          '')
      .toString()
      .trim();
  final uf = (cepObj['uf'] ??
          cepObj['estado'] ??
          endObj['uf'] ??
          endObj['estado'] ??
          mapa['uf'] ??
          mapa['estado'] ??
          '')
      .toString()
      .trim()
      .toUpperCase();
  final cepRaw = (cepObj['cep'] ??
          (endObj['cep'] is String ? endObj['cep'] : null) ??
          (mapa['cep'] is String ? mapa['cep'] : null) ??
          '')
      .toString()
      .trim();
  final complemento =
      (endObj['complemento'] ?? mapa['complemento'] ?? '').toString().trim();
  final referencia =
      (endObj['referencia'] ?? mapa['referencia'] ?? '').toString().trim();
  final id = endObj['id'] ?? mapa['endereco_id'] ?? mapa['id'];

  final numLimpo = numeroRaw.toLowerCase() == 'null' ? '' : numeroRaw;
  final bairroLimpo = bairro.toLowerCase() == 'null' ? '' : bairro;
  final cidadeLimpa = cidade.toLowerCase() == 'null' ? '' : cidade;
  final ufLimpa = uf.toLowerCase() == 'null' ? '' : uf;
  final cepLimpo = cepRaw.toLowerCase() == 'null' ? '' : cepRaw;
  final compLimpo = complemento.toLowerCase() == 'null' ? '' : complemento;
  final refLimpa = referencia.toLowerCase() == 'null' ? '' : referencia;

  return {
    if (id != null) 'id': id,
    'rua': rua,
    'logradouro': rua,
    'numero': numLimpo.isEmpty ? 'S/N' : numLimpo,
    'bairro': bairroLimpo,
    'cidade': cidadeLimpa,
    'uf': ufLimpa,
    'estado': ufLimpa,
    'cep': _formatarCep(cepLimpo),
    'complemento': compLimpo,
    'referencia': refLimpa,
    'padrao': endObj['padrao'] == true || mapa['padrao'] == true,
  };
}

List<Map<String, dynamic>> _extrairEnderecosDaResposta(dynamic body) {
  final resultado = <Map<String, dynamic>>[];
  if (body == null) return resultado;

  if (body is String) {
    final limpo = body.trim();
    if (limpo.isEmpty) return resultado;
    try {
      return _extrairEnderecosDaResposta(jsonDecode(limpo));
    } catch (_) {
      return resultado;
    }
  }

  if (body is List) {
    for (final item in body) {
      final norm = _normalizarEnderecoMapa(item);
      if (norm != null) resultado.add(norm);
    }
    return resultado;
  }

  if (body is Map) {
    // Formato padrão Xano: { "endereco": {...}, "cep": {...} } ou objeto user direto
    final direto = _normalizarEnderecoMapa(body);
    if (direto != null) {
      resultado.add(direto);
    }
    // Verifica objetos/listas aninhados (ex: user, usuario, enderecos, items, data)
    for (final chave in [
      'user',
      'usuario',
      'enderecos',
      'addresses',
      'items',
      'data',
      'result',
    ]) {
      final valor = body[chave];
      if (valor is List || valor is Map) {
        final extras = _extrairEnderecosDaResposta(valor);
        for (final e in extras) {
          resultado.add(e);
        }
      }
    }
  }

  return resultado;
}

String _assinaturaEndereco(Map<String, dynamic> e) {
  final rua = (e['rua'] ?? e['logradouro'] ?? '').toString().trim().toLowerCase();
  final num = (e['numero'] ?? '').toString().trim().toLowerCase();
  final cep = (e['cep'] ?? '').toString().replaceAll(RegExp(r'\D'), '');
  return '$rua|$num|$cep';
}

Future<void> persistirEnderecosAppState() async {
  try {
    final estado = FFAppState();
    final prefs = await SharedPreferences.getInstance();
    final lista = estado.enderecosSalvos
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
    final encoded = jsonEncode(lista);
    await prefs.setString(_chaveCacheEnderecos(estado), encoded);
    final uid = currentUserUid.trim().isNotEmpty
        ? currentUserUid.trim()
        : (estado.usuarioId > 0 ? estado.usuarioId.toString() : '');
    if (uid.isNotEmpty) {
      await prefs.setString('sm_enderecos_salvos_uid_$uid', encoded);
      await prefs.setString('ff_u_${uid}_enderecosSalvos', encoded);
    }
    final email = estado.usuarioEmail.trim().toLowerCase();
    if (email.isNotEmpty) {
      await prefs.setString('sm_enderecos_salvos_em_$email', encoded);
    }
  } catch (_) {}
}

Future<void> definirEnderecoPadraoAppState(int indice) async {
  final estado = FFAppState();
  final lista = estado.enderecosSalvos
      .whereType<Map>()
      .map((e) => Map<String, dynamic>.from(e))
      .toList();
  if (indice < 0 || indice >= lista.length) return;
  final atualizada = lista.asMap().entries.map((entry) {
    return {
      ...entry.value,
      'padrao': entry.key == indice,
    };
  }).toList();
  estado.update(() => estado.enderecosSalvos = atualizada);
  await persistirEnderecosAppState();
  EntregaCalculator.calcularParaEnderecoAtivo(forcar: true);
}

Future<void> enviarEnderecoParaServidor(Map<String, dynamic> end) async {
  try {
    String token = (currentAuthenticationToken ?? '').trim();
    if (token.isEmpty) return;

    final rua = (end['rua'] ?? end['logradouro'] ?? '').toString().trim();
    final numero = (end['numero'] ?? '').toString().trim();
    if (rua.isEmpty || numero.isEmpty) return;

    final cepDigitos =
        (end['cep'] ?? '').toString().replaceAll(RegExp(r'\D'), '');
    if (cepDigitos.length != 8) return;

    String bairro = (end['bairro'] ?? '').toString().trim();
    String cidade = (end['cidade'] ?? '').toString().trim();
    String uf = (end['uf'] ?? '').toString().trim().toUpperCase();

    if (cidade.isEmpty || uf.isEmpty) {
      try {
        final viaCep = await ConsultarCEPCall.call(cep: cepDigitos);
        if (viaCep.succeeded && ConsultarCEPCall.erro(viaCep.jsonBody) != true) {
          if (bairro.isEmpty) {
            bairro = (ConsultarCEPCall.bairro(viaCep.jsonBody) ?? '').trim();
          }
          if (cidade.isEmpty) {
            cidade =
                (ConsultarCEPCall.localidade(viaCep.jsonBody) ?? '').trim();
          }
          if (uf.isEmpty) {
            uf = (ConsultarCEPCall.uf(viaCep.jsonBody) ?? '')
                .trim()
                .toUpperCase();
          }
        }
      } catch (_) {}
    }

    if (cidade.isEmpty) cidade = 'Belo Horizonte';
    if (uf.length != 2) uf = 'MG';

    final uri =
        Uri.parse('https://x8ki-letl-twmt.n7.xano.io/api:LhnJd77U/enderecos');
    await http
        .post(
          uri,
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'cep': cepDigitos,
            'logradouro': rua,
            'numero': numero,
            'bairro': bairro.isEmpty ? 'Centro' : bairro,
            'cidade': cidade,
            'uf': uf,
            'complemento': (end['complemento'] ?? '').toString().trim(),
            'referencia': (end['referencia'] ?? '').toString().trim(),
          }),
        )
        .timeout(const Duration(seconds: 12));
  } catch (_) {}
}

Future<void> sincronizarEnderecoUsuario({
  String? tokenOverride,
  bool forcar = false,
  dynamic dadosLogin,
}) async {
  if (_syncEnderecoEmAndamento != null && !forcar) {
    return _syncEnderecoEmAndamento!;
  }

  Future<void> executar() async {
    final estado = FFAppState();

    // 1. Se vieram dados do usuário no response do login, sincroniza nome/telefone/e-mail
    if (dadosLogin is Map) {
      final userMap = dadosLogin['user'] is Map
          ? Map<String, dynamic>.from(dadosLogin['user'] as Map)
          : (dadosLogin['usuario'] is Map
              ? Map<String, dynamic>.from(dadosLogin['usuario'] as Map)
              : Map<String, dynamic>.from(dadosLogin));
      final nomeLogin =
          (userMap['name'] ?? userMap['nome'] ?? '').toString().trim();
      final telLogin = (userMap['celular'] ??
              userMap['telefone'] ??
              userMap['phone'] ??
              '')
          .toString()
          .trim();
      final emailLogin = (userMap['email'] ?? '').toString().trim();
      if (nomeLogin.isNotEmpty || telLogin.isNotEmpty || emailLogin.isNotEmpty) {
        estado.update(() {
          if (nomeLogin.isNotEmpty) estado.usuarioNome = nomeLogin;
          if (telLogin.isNotEmpty) estado.usuarioTelefone = telLogin;
          if (emailLogin.isNotEmpty) estado.usuarioEmail = emailLogin;
        });
      }
    }

    // 2. Restaura cache local da conta caso enderecosSalvos em memória esteja vazio
    if (estado.enderecosSalvos.isEmpty) {
      try {
        final prefs = await SharedPreferences.getInstance();
        final uid = currentUserUid.trim().isNotEmpty
            ? currentUserUid.trim()
            : (estado.usuarioId > 0 ? estado.usuarioId.toString() : '');
        final email = estado.usuarioEmail.trim().toLowerCase();
        final candidatosChaves = <String>[
          _chaveCacheEnderecos(estado),
          if (uid.isNotEmpty) 'sm_enderecos_salvos_uid_$uid',
          if (uid.isNotEmpty) 'ff_u_${uid}_enderecosSalvos',
          if (email.isNotEmpty) 'sm_enderecos_salvos_em_$email',
        ];
        String? cached;
        for (final k in candidatosChaves) {
          final v = prefs.getString(k);
          if (v != null && v.trim().isNotEmpty && v.trim() != '[]') {
            cached = v;
            break;
          }
        }
        if (cached != null && cached.trim().isNotEmpty) {
          final decoded = jsonDecode(cached);
          if (decoded is List && decoded.isNotEmpty) {
            final restaurados = decoded
                .whereType<Map>()
                .map((e) => Map<String, dynamic>.from(e))
                .toList();
            if (restaurados.isNotEmpty) {
              estado.update(() => estado.enderecosSalvos = restaurados);
            }
          }
        }
      } catch (_) {}
    }

    if (!forcar && estado.enderecosSalvos.isNotEmpty) {
      String tokenRapido = (tokenOverride ?? currentAuthenticationToken ?? '').trim();
      if (tokenRapido.isEmpty) {
        try {
          await authManager.initialize();
          tokenRapido = (currentAuthenticationToken ?? '').trim();
        } catch (_) {}
      }
      if (tokenRapido.isNotEmpty) {
        await _sincronizarStatusPrimeiraCompra(tokenRapido);
      }
      EntregaCalculator.calcularParaEnderecoAtivo();
      return;
    }

    // 3. Garante token carregado (inclusive ao reabrir app já autenticado)
    String token = (tokenOverride ?? currentAuthenticationToken ?? '').trim();
    if (token.isEmpty) {
      try {
        await authManager.initialize();
        token = (currentAuthenticationToken ?? '').trim();
      } catch (_) {}
    }

    if (token.isNotEmpty) {
      _sincronizarStatusPrimeiraCompra(token);
    }

    // 4. Coleta endereços vindos tanto do login quanto da API /enderecos/atual
    final remotos = <Map<String, dynamic>>[];
    if (dadosLogin != null) {
      remotos.addAll(_extrairEnderecosDaResposta(dadosLogin));
    }

    if (token.isNotEmpty) {
      try {
        final resp = await BuscarEnderecoAtualCall.call(token: token);
        if (resp.succeeded) {
          remotos.addAll(_extrairEnderecosDaResposta(resp.jsonBody));
        }
      } catch (_) {}
    }

    final locais = estado.enderecosSalvos
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();

    if (remotos.isEmpty) {
      if (locais.isNotEmpty) {
        final padraoLocal = locais.firstWhere(
          (e) => e['padrao'] == true,
          orElse: () => locais.first,
        );
        await persistirEnderecosAppState();
        if (token.isNotEmpty) {
          enviarEnderecoParaServidor(padraoLocal);
        }
      }
      return;
    }

    // 5. Mescla sem duplicar preservando a seleção atual (ou ativando o remoto se lista estava vazia)

    final jaTemPadraoLocal = locais.any((e) => e['padrao'] == true);
    final assinaturasVistas = <String>{};
    final mesclados = <Map<String, dynamic>>[];

    for (final r in remotos) {
      final sig = _assinaturaEndereco(r);
      if (sig.isEmpty || !assinaturasVistas.add(sig)) continue;
      final idxLocal = locais.indexWhere((l) => _assinaturaEndereco(l) == sig);
      if (idxLocal >= 0) {
        final l = locais[idxLocal];
        mesclados.add({
          ...l,
          ...r,
          'padrao': l['padrao'] == true || (!jaTemPadraoLocal && mesclados.isEmpty),
        });
      } else {
        mesclados.add({
          ...r,
          'padrao': !jaTemPadraoLocal && mesclados.isEmpty,
        });
      }
    }

    for (final l in locais) {
      final sig = _assinaturaEndereco(l);
      if (sig.isEmpty || !assinaturasVistas.add(sig)) continue;
      mesclados.add(l);
    }

    if (mesclados.isNotEmpty && !mesclados.any((e) => e['padrao'] == true)) {
      mesclados[0] = {...mesclados[0], 'padrao': true};
    }

    estado.update(() => estado.enderecosSalvos = mesclados);
    await persistirEnderecosAppState();
    EntregaCalculator.calcularParaEnderecoAtivo();
  }

  final future = executar();
  _syncEnderecoEmAndamento = future;
  try {
    await future;
  } finally {
    if (identical(_syncEnderecoEmAndamento, future)) {
      _syncEnderecoEmAndamento = null;
    }
  }
}
