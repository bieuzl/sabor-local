// Automatic FlutterFlow imports
import '/flutter_flow/ff_builtin_enums.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/custom_code/actions/index.dart'; // Imports other custom actions
import '/flutter_flow/custom_functions.dart'; // Imports custom functions
import 'package:flutter/material.dart' hide RepeatMode;
// Begin custom action code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '/auth/custom_auth/auth_util.dart';
import '/services/perfil_usuario_service.dart';

Future<void> abrirEditarPerfil(BuildContext context) async {
  const verde = Color(0xFF1B3B1A);
  const dourado = Color(0xFFE89B25);
  const fundoGelo = Color(0xFFF6F7F9);
  const borda = Color(0xFFECEEF2);
  const texto = Color(0xFF111827);
  const textoSuave = Color(0xFF6B7280);

  final estado = FFAppState();
  if (estado.nomeCompletoReal.isEmpty) {
    await PerfilUsuarioService.sincronizarPerfilXano(forcar: true);
  }
  if (!context.mounted) return;
  final nomeInicial = estado.nomeCompletoReal;
  final nomeCtrl = TextEditingController(text: nomeInicial);
  final telefoneCtrl = TextEditingController(text: estado.usuarioTelefone);
  final emailCtrl = TextEditingController(text: estado.usuarioEmail);
  String fotoAtual = estado.usuarioFotoUrl.trim();
  final formKey = GlobalKey<FormState>();

  String iniciaisDe(String nome) {
    final limpo = nome.trim();
    if (limpo.isEmpty || limpo.toLowerCase().startsWith('cliente sabor')) {
      return '';
    }
    final partes =
        limpo.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (partes.isEmpty) return '';
    if (partes.length == 1) return partes.first[0].toUpperCase();
    return '${partes.first[0]}${partes.last[0]}'.toUpperCase();
  }

  InputDecoration campo(String label, String hint, IconData icon) =>
      InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: const TextStyle(color: textoSuave, fontSize: 13),
        hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 13),
        prefixIcon: Icon(icon, color: verde, size: 20),
        filled: true,
        fillColor: fundoGelo,
        isDense: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: borda),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: borda),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: verde, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: Color(0xFFD9381E)),
        ),
      );

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetCtx) => StatefulBuilder(
      builder: (sheetCtx, setSheetState) {
        final previewFoto = fotoAtual.trim();
        final previewIniciais = iniciaisDe(nomeCtrl.text);

        Widget fallbackAvatar() => previewIniciais.isNotEmpty
            ? Text(
                previewIniciais,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                ),
              )
            : const Icon(
                Icons.person_outline_rounded,
                color: Colors.white,
                size: 36,
              );

        Widget imagemAvatar() {
          if (previewFoto.startsWith('http')) {
            return CachedNetworkImage(
              imageUrl: previewFoto,
              width: 82,
              height: 82,
              fit: BoxFit.cover,
              errorWidget: (_, __, ___) => fallbackAvatar(),
            );
          }
          if (previewFoto.isNotEmpty) {
            final arquivo = File(previewFoto);
            if (arquivo.existsSync()) {
              return Image.file(
                arquivo,
                width: 82,
                height: 82,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => fallbackAvatar(),
              );
            }
          }
          return fallbackAvatar();
        }

        Future<void> selecionarFotoGaleria() async {
          final novoCaminho =
              await PerfilUsuarioService.escolherESalvarFotoPerfil(sheetCtx);
          if (novoCaminho != null && novoCaminho.isNotEmpty && sheetCtx.mounted) {
            setSheetState(() {
              fotoAtual = novoCaminho;
            });
          }
        }

        return Container(
          decoration: const BoxDecoration(
            color: fundoGelo,
            borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
          ),
          padding: EdgeInsets.fromLTRB(
            20,
            12,
            20,
            MediaQuery.of(sheetCtx).viewInsets.bottom +
                MediaQuery.of(sheetCtx).padding.bottom +
                20,
          ),
          child: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD1D5DB),
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.manage_accounts_outlined,
                            color: verde,
                            size: 22,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Editar Perfil',
                            style: TextStyle(
                              color: texto,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(sheetCtx).pop(),
                        icon: const Icon(Icons.close, color: textoSuave),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Toque na foto para escolher uma imagem da galeria e atualize seus dados.',
                    style: TextStyle(color: textoSuave, fontSize: 12.5),
                  ),
                  const SizedBox(height: 16),
                  // Avatar grande tocável + badge discreto de câmera
                  Center(
                    child: GestureDetector(
                      onTap: selecionarFotoGaleria,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: 82,
                            height: 82,
                            decoration: BoxDecoration(
                              color: verde,
                              shape: BoxShape.circle,
                              border: Border.all(color: dourado, width: 2.6),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x221B3B1A),
                                  blurRadius: 12,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            clipBehavior: Clip.antiAlias,
                            alignment: Alignment.center,
                            child: imagemAvatar(),
                          ),
                          Positioned(
                            right: -2,
                            bottom: -2,
                            child: Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: dourado,
                                shape: BoxShape.circle,
                                border: Border.all(color: verde, width: 2),
                              ),
                              child: const Icon(
                                Icons.camera_alt_rounded,
                                color: verde,
                                size: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: OutlinedButton.icon(
                      onPressed: selecionarFotoGaleria,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: verde,
                        backgroundColor: Colors.white,
                        side: BorderSide(
                          color: verde.withValues(alpha: 0.30),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 9,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                      icon: const Icon(
                        Icons.photo_library_outlined,
                        size: 17,
                      ),
                      label: const Text(
                        'Escolher foto da galeria',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        TextFormField(
                          controller: nomeCtrl,
                          textCapitalization: TextCapitalization.words,
                          onChanged: (_) => setSheetState(() {}),
                          style: const TextStyle(color: texto, fontSize: 14),
                          decoration: campo(
                            'Nome Completo',
                            'Ex: Maria Aparecida Silva',
                            Icons.person_outline,
                          ),
                          validator: (v) => (v ?? '').trim().isEmpty
                              ? 'Informe seu nome completo.'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: telefoneCtrl,
                          keyboardType: TextInputType.phone,
                          style: const TextStyle(color: texto, fontSize: 14),
                          decoration: campo(
                            'Telefone / WhatsApp',
                            '(11) 99999-9999',
                            Icons.phone_outlined,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          style: const TextStyle(color: texto, fontSize: 14),
                          decoration: campo(
                            'E-mail',
                            'seu@email.com',
                            Icons.mail_outline,
                          ),
                          validator: (v) {
                            final txt = (v ?? '').trim();
                            if (txt.isEmpty) return null;
                            final ok = RegExp(
                                    r'^[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$')
                                .hasMatch(txt);
                            return ok ? null : 'Digite um e-mail válido.';
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 50,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: verde,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                      onPressed: () async {
                        if (!(formKey.currentState?.validate() ?? false)) {
                          return;
                        }
                        final novoNome = nomeCtrl.text.trim();
                        final novoTel = telefoneCtrl.text.trim();
                        final novoEmail = emailCtrl.text.trim();

                        estado.update(() {
                          estado.usuarioNome = novoNome;
                          estado.usuarioTelefone = novoTel;
                          estado.usuarioEmail = novoEmail;
                          if (fotoAtual.trim().isNotEmpty) {
                            estado.usuarioFotoUrl = fotoAtual.trim();
                          }
                        });

                        try {
                          final prefs = await SharedPreferences.getInstance();
                          await prefs.setString('ff_usuarioNome', novoNome);
                          await prefs.setString('ff_usuarioTelefone', novoTel);
                          await prefs.setString('ff_usuarioEmail', novoEmail);
                          final uid = currentUserUid.trim();
                          if (uid.isNotEmpty) {
                            await prefs.setString(
                              'ff_u_${uid}_usuarioNome',
                              novoNome,
                            );
                            await prefs.setString(
                              'ff_u_${uid}_usuarioTelefone',
                              novoTel,
                            );
                          }
                        } catch (_) {}

                        if (!sheetCtx.mounted) return;
                        Navigator.of(sheetCtx).pop();
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            SnackBar(
                              backgroundColor: verde,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              content: const Text(
                                'Perfil atualizado com sucesso!',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          );
                      },
                      child: const Text(
                        'Salvar Alterações',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
  nomeCtrl.dispose();
  telefoneCtrl.dispose();
  emailCtrl.dispose();
}
