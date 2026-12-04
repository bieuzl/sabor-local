import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '/app_state.dart';
import '/auth/custom_auth/auth_util.dart';
import '/backend/api_requests/api_calls.dart';

class PerfilUsuarioService {
  static bool _syncEmAndamento = false;
  static bool _syncConcluidoSessao = false;

  static void resetarCacheSessao() {
    _syncConcluidoSessao = false;
  }

  static int? _parseIntPositivo(dynamic raw) {
    if (raw == null) return null;
    if (raw is int) return raw > 0 ? raw : null;
    final txt = raw.toString().trim();
    if (txt.isEmpty || txt.toLowerCase() == 'null') return null;
    final parsed = int.tryParse(txt);
    return (parsed != null && parsed > 0) ? parsed : null;
  }

  /// Extrai o nome real de um payload JSON do Xano aceitando:
  /// `user.name`, `user.nome`, `name`, `nome`, `full_name`, `nome_completo`.
  static String extrairNomeDePayload(dynamic raw) {
    if (raw is! Map) return '';
    final map = Map<String, dynamic>.from(raw);
    final userMap = map['user'] is Map
        ? Map<String, dynamic>.from(map['user'] as Map)
        : null;

    final candidatos = <dynamic>[
      userMap?['name'],
      userMap?['nome'],
      userMap?['full_name'],
      userMap?['nome_completo'],
      map['name'],
      map['nome'],
      map['full_name'],
      map['nome_completo'],
    ];
    for (final c in candidatos) {
      final s = (c ?? '').toString().trim();
      if (!FFAppState.ehNomePlaceholder(s)) return s;
    }
    return '';
  }

  /// Extrai telefone/celular real de um payload JSON do Xano.
  static String extrairTelefoneDePayload(dynamic raw) {
    if (raw is! Map) return '';
    final map = Map<String, dynamic>.from(raw);
    final userMap = map['user'] is Map
        ? Map<String, dynamic>.from(map['user'] as Map)
        : null;

    final candidatos = <dynamic>[
      userMap?['celular'],
      userMap?['telefone'],
      userMap?['phone'],
      userMap?['whatsapp'],
      map['celular'],
      map['telefone'],
      map['phone'],
      map['whatsapp'],
    ];
    for (final c in candidatos) {
      final s = (c ?? '').toString().trim();
      if (s.isNotEmpty && s.toLowerCase() != 'null') return s;
    }
    return '';
  }

  /// Extrai user_id inteiro de um payload JSON do Xano.
  static int? extrairUserIdDePayload(dynamic raw) {
    if (raw is! Map) return null;
    final map = Map<String, dynamic>.from(raw);
    final userMap = map['user'] is Map
        ? Map<String, dynamic>.from(map['user'] as Map)
        : null;

    return _parseIntPositivo(
      userMap?['id'] ??
          userMap?['user_id'] ??
          map['user_id'] ??
          map['id'],
    );
  }

  /// Extrai e-mail de um payload JSON do Xano.
  static String extrairEmailDePayload(dynamic raw) {
    if (raw is! Map) return '';
    final map = Map<String, dynamic>.from(raw);
    final userMap = map['user'] is Map
        ? Map<String, dynamic>.from(map['user'] as Map)
        : null;
    final email = (userMap?['email'] ?? map['email'] ?? '').toString().trim();
    if (email.isEmpty || email.toLowerCase() == 'null') return '';
    return email.toLowerCase();
  }

  /// Salva `id`, `nome`, `email` e `telefone` em `FFAppState` e `SharedPreferences`.
  static Future<void> persistirDadosUsuarioLocal({
    int? userId,
    String? nome,
    String? email,
    String? telefone,
  }) async {
    final estado = FFAppState();
    final nomeLimpo = (nome ?? '').trim();
    final emailLimpo = (email ?? '').trim().toLowerCase();
    final telLimpo = (telefone ?? '').trim();

    if (userId != null && userId > 0) {
      estado.usuarioId = userId;
    }
    if (nomeLimpo.isNotEmpty && !FFAppState.ehNomePlaceholder(nomeLimpo)) {
      estado.usuarioNome = nomeLimpo;
    }
    if (emailLimpo.isNotEmpty && emailLimpo != 'null') {
      estado.usuarioEmail = emailLimpo;
    }
    if (telLimpo.isNotEmpty && telLimpo.toLowerCase() != 'null') {
      estado.usuarioTelefone = telLimpo;
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final uidChave = (userId != null && userId > 0)
          ? userId.toString()
          : currentUserUid.trim();
      if (userId != null && userId > 0) {
        await prefs.setInt('ff_usuarioId', userId);
      }
      if (nomeLimpo.isNotEmpty && !FFAppState.ehNomePlaceholder(nomeLimpo)) {
        await prefs.setString('ff_usuarioNome', nomeLimpo);
        if (uidChave.isNotEmpty) {
          await prefs.setString('ff_u_${uidChave}_usuarioNome', nomeLimpo);
        }
      }
      if (emailLimpo.isNotEmpty && emailLimpo != 'null') {
        await prefs.setString('ff_usuarioEmail', emailLimpo);
      }
      if (telLimpo.isNotEmpty && telLimpo.toLowerCase() != 'null') {
        await prefs.setString('ff_usuarioTelefone', telLimpo);
        if (uidChave.isNotEmpty) {
          await prefs.setString('ff_u_${uidChave}_usuarioTelefone', telLimpo);
        }
      }
    } catch (_) {}
  }

  /// Sincroniza os dados reais do usuário autenticado via GET /auth/me no Xano
  /// (user_id, nome completo, e-mail e celular/telefone) e retorna o payload JSON.
  static Future<Map<String, dynamic>?> sincronizarPerfilXano({
    bool forcar = false,
    String? tokenOverride,
  }) async {
    if (_syncEmAndamento) return null;
    final estado = FFAppState();
    final temNomeReal = estado.primeiroNomeUsuario.isNotEmpty;
    if (!forcar && _syncConcluidoSessao && estado.usuarioId > 0 && temNomeReal) {
      return null;
    }

    final token = (tokenOverride ?? currentAuthenticationToken ?? '').trim();
    if (token.isEmpty) return null;

    _syncEmAndamento = true;
    try {
      final resp = await GetCurrentUserCall.call(token: token);
      if (resp.succeeded && resp.jsonBody is Map) {
        final map = Map<String, dynamic>.from(resp.jsonBody as Map);
        final userMap = map['user'] is Map
            ? Map<String, dynamic>.from(map['user'] as Map)
            : map;

        final idApi = extrairUserIdDePayload(map);
        final nomeApi = extrairNomeDePayload(map);
        final emailApi =
            (userMap['email'] ?? map['email'] ?? '').toString().trim();
        final telApi = extrairTelefoneDePayload(map);

        if (idApi != null && idApi > 0) {
          estado.usuarioId = idApi;
        }
        if (nomeApi.isNotEmpty && !FFAppState.ehNomePlaceholder(nomeApi)) {
          estado.usuarioNome = nomeApi;
        }
        if (emailApi.isNotEmpty && emailApi.toLowerCase() != 'null') {
          estado.usuarioEmail = emailApi;
        }
        if (telApi.isNotEmpty && telApi.toLowerCase() != 'null') {
          estado.usuarioTelefone = telApi;
        }

        // Persistência explícita imediata em SharedPreferences
        try {
          final prefs = await SharedPreferences.getInstance();
          final uidChave = (idApi != null && idApi > 0)
              ? idApi.toString()
              : currentUserUid.trim();
          if (idApi != null && idApi > 0) {
            await prefs.setInt('ff_usuarioId', idApi);
          }
          if (nomeApi.isNotEmpty && !FFAppState.ehNomePlaceholder(nomeApi)) {
            await prefs.setString('ff_usuarioNome', nomeApi);
            if (uidChave.isNotEmpty) {
              await prefs.setString('ff_u_${uidChave}_usuarioNome', nomeApi);
            }
          }
          if (emailApi.isNotEmpty && emailApi.toLowerCase() != 'null') {
            await prefs.setString('ff_usuarioEmail', emailApi);
          }
          if (telApi.isNotEmpty && telApi.toLowerCase() != 'null') {
            await prefs.setString('ff_usuarioTelefone', telApi);
            if (uidChave.isNotEmpty) {
              await prefs.setString('ff_u_${uidChave}_usuarioTelefone', telApi);
            }
          }
        } catch (_) {}

        _syncConcluidoSessao = true;
        return map;
      }
    } catch (_) {
      // Fallback silencioso para os dados persistidos localmente
    } finally {
      _syncEmAndamento = false;
    }
    return null;
  }

  /// Resolve o `user_id` inteiro do usuário logado buscando em:
  /// 1) FFAppState.usuarioId
  /// 2) currentUserUid / FFAppState.usuarioEscopoUid
  /// 3) SharedPreferences (ff_usuarioId, _auth_uid_, user_id)
  /// 4) Fallback remoto via GET /auth/me com o token Bearer atual
  static Future<int?> resolverUserIdLogado() async {
    final estado = FFAppState();
    if (estado.usuarioId > 0) return estado.usuarioId;

    final direto = _parseIntPositivo(currentUserUid) ??
        _parseIntPositivo(estado.usuarioEscopoUid) ??
        _parseIntPositivo(authManager.uid);
    if (direto != null) {
      estado.usuarioId = direto;
      return direto;
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final salvoInt = _parseIntPositivo(prefs.getInt('ff_usuarioId')) ??
          _parseIntPositivo(prefs.getString('_auth_uid_')) ??
          _parseIntPositivo(prefs.getString('user_id'));
      if (salvoInt != null) {
        estado.usuarioId = salvoInt;
        return salvoInt;
      }
    } catch (_) {}

    await sincronizarPerfilXano(forcar: true);
    if (estado.usuarioId > 0) return estado.usuarioId;
    return null;
  }

  /// Restaura foto de perfil persistida por usuário (se existir no dispositivo).
  static Future<void> garantirFotoPersistidaCarregada() async {
    final estado = FFAppState();
    final atual = estado.usuarioFotoUrl.trim();
    if (atual.isNotEmpty) {
      if (atual.startsWith('http') || File(atual).existsSync()) {
        return;
      }
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      final uid = currentUserUid.trim();
      final porUid =
          uid.isNotEmpty ? prefs.getString('ff_u_${uid}_usuarioFotoUrl') : null;
      final global = prefs.getString('ff_usuarioFotoUrl');
      final candidato = (porUid ?? global ?? '').trim();
      if (candidato.isNotEmpty &&
          (candidato.startsWith('http') || File(candidato).existsSync())) {
        estado.usuarioFotoUrl = candidato;
      }
    } catch (_) {}
  }

  /// Abre a galeria do iPhone, copia a imagem escolhida para o diretório
  /// permanente de documentos do app e salva o caminho em SharedPreferences + FFAppState.
  static Future<String?> escolherESalvarFotoPerfil(BuildContext context) async {
    final estado = FFAppState();
    if (estado.vibracaoESons) {
      HapticFeedback.lightImpact();
    }
    try {
      final picker = ImagePicker();
      final XFile? selecionado = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 900,
        maxHeight: 900,
        imageQuality: 85,
      );
      if (selecionado == null) return null;

      final docsDir = await getApplicationDocumentsDirectory();
      final uidLimpo = currentUserUid
          .trim()
          .replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '');
      final prefixo = uidLimpo.isNotEmpty ? uidLimpo : 'user';
      final ts = DateTime.now().millisecondsSinceEpoch;
      final destino = File('${docsDir.path}/avatar_${prefixo}_$ts.jpg');

      final fotoAnterior = estado.usuarioFotoUrl.trim();
      await File(selecionado.path).copy(destino.path);

      if (fotoAnterior.isNotEmpty &&
          !fotoAnterior.startsWith('http') &&
          fotoAnterior != destino.path) {
        try {
          final arqAntigo = File(fotoAnterior);
          if (await arqAntigo.exists()) {
            await arqAntigo.delete();
          }
        } catch (_) {}
      }

      estado.usuarioFotoUrl = destino.path;
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('ff_usuarioFotoUrl', destino.path);
        if (uidLimpo.isNotEmpty) {
          await prefs.setString(
            'ff_u_${currentUserUid.trim()}_usuarioFotoUrl',
            destino.path,
          );
        }
      } catch (_) {}

      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              backgroundColor: const Color(0xFF1B3B1A),
              behavior: SnackBarBehavior.floating,
              duration: const Duration(milliseconds: 2200),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              content: const Text(
                'Foto de perfil atualizada!',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          );
      }
      return destino.path;
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              backgroundColor: const Color(0xFFD9381E),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              content: const Text(
                'Não foi possível acessar a galeria. Verifique a permissão de Fotos nos Ajustes.',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          );
      }
      return null;
    }
  }
}
