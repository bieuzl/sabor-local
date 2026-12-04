// Automatic FlutterFlow imports
import '/flutter_flow/ff_builtin_enums.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/custom_code/widgets/index.dart'; // Imports other custom widgets
import '/custom_code/actions/index.dart'; // Imports custom actions
import '/flutter_flow/custom_functions.dart'; // Imports custom functions
import 'package:flutter/material.dart' hide RepeatMode;
// Begin custom widget code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/services.dart';
import '/auth/custom_auth/auth_util.dart';
import '/services/perfil_usuario_service.dart';

/// Avatar circular reutilizável do usuário (foto local persistida ou remota, ou iniciais estilizadas
/// com borda dourada e ícone discreto de câmera opcional — usado no topo da Home, no Drawer e na aba Perfil).
class AvatarPerfilSaborMineiro extends StatelessWidget {
  const AvatarPerfilSaborMineiro({
    super.key,
    this.tamanho = 42,
    this.mostrarSeloDourado = false,
    this.mostrarIconeCamera = false,
    this.corFundo,
  });

  final double tamanho;
  final bool mostrarSeloDourado;
  final bool mostrarIconeCamera;
  final Color? corFundo;

  static const Color _verde = Color(0xFF1B3B1A);
  static const Color _verdeAvatar = Color(0xFF264E24);
  static const Color _dourado = Color(0xFFE89B25);

  static String iniciaisDe(String nome) {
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

  @override
  Widget build(BuildContext context) {
    final estado = FFAppState();
    return AnimatedBuilder(
      animation: estado,
      builder: (context, _) {
        final nome = estado.usuarioNome.trim();
        final fotoUrl = estado.usuarioFotoUrl.trim();
        final iniciais = iniciaisDe(nome);
        final bg = corFundo ?? _verdeAvatar;

        Widget fallback() {
          if (iniciais.isNotEmpty) {
            return Center(
              child: Text(
                iniciais,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: tamanho * 0.37,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.4,
                  height: 1.0,
                ),
              ),
            );
          }
          return Center(
            child: Icon(
              Icons.person_rounded,
              color: Colors.white,
              size: tamanho * 0.54,
            ),
          );
        }

        Widget imagemPerfil() {
          if (fotoUrl.startsWith('http')) {
            return CachedNetworkImage(
              imageUrl: fotoUrl,
              width: tamanho,
              height: tamanho,
              fit: BoxFit.cover,
              placeholder: (_, __) => fallback(),
              errorWidget: (_, __, ___) => fallback(),
            );
          }
          if (fotoUrl.isNotEmpty) {
            final arquivo = File(fotoUrl);
            if (arquivo.existsSync()) {
              return Image.file(
                arquivo,
                width: tamanho,
                height: tamanho,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => fallback(),
              );
            }
          }
          return fallback();
        }

        final bool exibirCamera = mostrarIconeCamera;
        final bool exibirMenuSelo = !exibirCamera && mostrarSeloDourado;
        final double tamSelo = tamanho >= 50 ? 20 : 16;

        return Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: tamanho,
              height: tamanho,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: bg,
                border: Border.all(
                  color: _dourado.withValues(alpha: 0.92),
                  width: tamanho >= 52 ? 2.2 : 1.8,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x2B000000),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: ClipOval(child: imagemPerfil()),
            ),
            if (exibirCamera || exibirMenuSelo)
              Positioned(
                right: -2,
                bottom: -2,
                child: Container(
                  width: tamSelo,
                  height: tamSelo,
                  decoration: BoxDecoration(
                    color: _dourado,
                    shape: BoxShape.circle,
                    border: Border.all(color: _verde, width: 1.6),
                  ),
                  child: Icon(
                    exibirCamera
                        ? Icons.camera_alt_rounded
                        : Icons.menu_rounded,
                    size: tamanho >= 50 ? 10.5 : 9,
                    color: _verde,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Drawer lateral do Sabor Mineiro que abre ao tocar no avatar no topo da Home.
class DrawerPerfilSaborMineiro extends StatelessWidget {
  const DrawerPerfilSaborMineiro({
    super.key,
    this.hostContext,
  });

  final BuildContext? hostContext;

  @override
  Widget build(BuildContext context) {
    final largura = MediaQuery.sizeOf(context).width * 0.84;
    return Drawer(
      width: largura,
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(24)),
      ),
      child: SafeArea(
        bottom: true,
        child: ConteudoPerfilEstilo99(
          emDrawer: true,
          hostContext: hostContext,
        ),
      ),
    );
  }
}

/// Experiência unificada de Perfil & Operação do Sabor Mineiro (100% funcional localmente)
/// usada no Drawer lateral da Home e na rota Perfil caso acessada diretamente.
class ConteudoPerfilEstilo99 extends StatelessWidget {
  const ConteudoPerfilEstilo99({
    super.key,
    this.emDrawer = false,
    this.hostContext,
  });

  final bool emDrawer;
  final BuildContext? hostContext;

  static const Color _verde = Color(0xFF1B3B1A);
  static const Color _verdeSucesso = Color(0xFF1F7A3A);
  static const Color _terracota = Color(0xFF1B3B1A);
  static const Color _dourado = Color(0xFFE89B25);
  static const Color _vermelho = Color(0xFFD9381E);
  static const Color _creme = Color(0xFFF6F7F9);
  static const Color _cremeSurface = Color(0xFFF6F7F9);
  static const Color _borda = Color(0xFFECEEF2);
  static const Color _texto = Color(0xFF111827);
  static const Color _textoSuave = Color(0xFF6B7280);

  static const String _enderecoCozinha =
      'Rua Cubatão, 726 — Paraíso, São Paulo - SP';

  void _executarAcao(
    BuildContext context,
    void Function(BuildContext ctx) acao,
  ) {
    HapticFeedback.selectionClick();
    final alvo = hostContext ?? context;
    if (emDrawer) {
      Navigator.of(context).pop();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (alvo.mounted) acao(alvo);
      });
    } else {
      if (alvo.mounted) acao(alvo);
    }
  }

  String _formatarReais(dynamic valor) {
    final n = valor is num
        ? valor.toDouble()
        : (double.tryParse(valor.toString().replaceAll(',', '.')) ?? 0.0);
    return 'R\$ ${n.toStringAsFixed(2).replaceAll('.', ',')}';
  }

  void _adicionarFavoritoASacola(
    BuildContext context,
    FFAppState estado,
    Map<String, dynamic> prod,
  ) {
    HapticFeedback.lightImpact();
    final id = (prod['id'] ?? prod['nome'] ?? '').toString().trim();
    final nome = (prod['nome'] ?? 'Prato Sabor Local').toString().trim();
    final precoDouble = prod['preco'] is num
        ? (prod['preco'] as num).toDouble()
        : (double.tryParse(
                (prod['preco'] ?? '0').toString().replaceAll(',', '.')) ??
            0.0);
    final precoCentavos = (precoDouble * 100).round();
    final urlImg = (prod['url_imagem'] ?? '').toString();

    final itens = estado.carrinhoItens
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
    final idx = itens.indexWhere(
      (l) =>
          l['id']?.toString() == id &&
          (l['observacao']?.toString().trim() ?? '').isEmpty &&
          l['precoCentavos'] == precoCentavos,
    );
    if (idx >= 0) {
      final q = (itens[idx]['quantidade'] as int?) ?? 1;
      itens[idx] = {...itens[idx], 'quantidade': q + 1};
    } else {
      itens.add({
        'id': id,
        'nome': nome,
        'url_imagem': urlImg,
        'precoCentavos': precoCentavos,
        'quantidade': 1,
      });
    }
    estado.update(() => estado.carrinhoItens = itens);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(milliseconds: 1600),
          backgroundColor: _verde,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          content: Text(
            '$nome adicionado à sacola!',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          action: SnackBarAction(
            label: 'Ver sacola',
            textColor: _dourado,
            onPressed: () {
              if (context.mounted) context.pushNamed('carrinho');
            },
          ),
        ),
      );
  }

  Future<void> _abrirSheetFavoritos(BuildContext context) async {
    final estado = FFAppState();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => AnimatedBuilder(
        animation: estado,
        builder: (sheetCtx, _) {
          final favoritos = estado.favoritosProdutosList;
          return Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(sheetCtx).size.height * 0.82,
            ),
            decoration: const BoxDecoration(
              color: _creme,
              borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
            ),
            padding: EdgeInsets.fromLTRB(
              18,
              12,
              18,
              MediaQuery.of(sheetCtx).padding.bottom + 18,
            ),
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
                      color: _borda,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                Row(
                  children: [
                    const Icon(
                      Icons.favorite_rounded,
                      color: _vermelho,
                      size: 22,
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Meus Favoritos',
                        style: TextStyle(
                          color: _verde,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(sheetCtx).pop(),
                      icon: const Icon(Icons.close_rounded, color: _textoSuave),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                if (favoritos.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(24),
                    margin: const EdgeInsets.only(top: 6, bottom: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: _borda),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.favorite_border_rounded,
                          size: 42,
                          color: _terracota,
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Você ainda não salvou favoritos',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: _verde,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Toque no coração de qualquer prato na Home ou no Cardápio para acessá-lo em 1 toque.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: _textoSuave,
                            fontSize: 12.5,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 14),
                        FilledButton.icon(
                          onPressed: () {
                            Navigator.of(sheetCtx).pop();
                            context.goNamed('cardapio');
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: _verde,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: const Icon(
                            Icons.restaurant_menu_rounded,
                            size: 18,
                          ),
                          label: const Text(
                            'Explorar cardápio',
                            style: TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: favoritos.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (_, i) {
                        final prod = favoritos[i];
                        final id = (prod['id'] ?? '').toString();
                        final nome = (prod['nome'] ?? 'Prato Sabor Local')
                            .toString();
                        final img = (prod['url_imagem'] ?? '').toString().trim();
                        return InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () {
                            Navigator.of(sheetCtx).pop();
                            context.pushNamed(
                              'descricao',
                              queryParameters: {
                                'produto':
                                    serializeParam(prod, ParamType.JSON),
                              }.withoutNulls,
                              extra: <String, dynamic>{'produto': prod},
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: _borda),
                            ),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: img.isNotEmpty
                                      ? CachedNetworkImage(
                                          imageUrl: img,
                                          width: 60,
                                          height: 60,
                                          fit: BoxFit.cover,
                                          errorWidget: (_, __, ___) =>
                                              Container(
                                            width: 60,
                                            height: 60,
                                            color: _cremeSurface,
                                            child: const Icon(
                                              Icons.restaurant_rounded,
                                              color: _terracota,
                                            ),
                                          ),
                                        )
                                      : Container(
                                          width: 60,
                                          height: 60,
                                          color: _cremeSurface,
                                          child: const Icon(
                                            Icons.restaurant_rounded,
                                            color: _terracota,
                                          ),
                                        ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        nome,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: _texto,
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w800,
                                          height: 1.2,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        _formatarReais(prod['preco']),
                                        style: const TextStyle(
                                          color: _verde,
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Remover dos favoritos',
                                  onPressed: () {
                                    HapticFeedback.lightImpact();
                                    estado.toggleFavorito(id);
                                  },
                                  icon: const Icon(
                                    Icons.favorite_rounded,
                                    color: _vermelho,
                                    size: 20,
                                  ),
                                ),
                                SizedBox(
                                  height: 34,
                                  child: FilledButton(
                                    onPressed: () => _adicionarFavoritoASacola(
                                      context,
                                      estado,
                                      prod,
                                    ),
                                    style: FilledButton.styleFrom(
                                      backgroundColor: _verde,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                    child: const Text(
                                      '+ Sacola',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _abrirSheetNotificacoes(BuildContext context) async {
    final estado = FFAppState();
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetCtx) => AnimatedBuilder(
        animation: estado,
        builder: (sheetCtx, _) => Container(
          decoration: const BoxDecoration(
            color: _creme,
            borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
          ),
          padding: EdgeInsets.fromLTRB(
            20,
            12,
            20,
            MediaQuery.of(sheetCtx).padding.bottom + 20,
          ),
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
                    color: _borda,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              Row(
                children: [
                  const Icon(
                    Icons.notifications_active_outlined,
                    color: _verde,
                    size: 22,
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Notificações',
                      style: TextStyle(
                        color: _verde,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(sheetCtx).pop(),
                    icon: const Icon(Icons.close_rounded, color: _textoSuave),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: _borda),
                ),
                child: Column(
                  children: [
                    SwitchListTile.adaptive(
                      value: estado.notifStatusPedido,
                      activeColor: _verde,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      title: const Text(
                        'Status do pedido',
                        style: TextStyle(
                          color: _texto,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      subtitle: const Text(
                        'Avisos quando o pedido for confirmado e entrar em preparo na cozinha.',
                        style: TextStyle(
                          color: _textoSuave,
                          fontSize: 12,
                          height: 1.3,
                        ),
                      ),
                      onChanged: (v) {
                        HapticFeedback.selectionClick();
                        estado.notifStatusPedido = v;
                      },
                    ),
                    const Divider(height: 1, color: _borda),
                    SwitchListTile.adaptive(
                      value: estado.notifAlertasEntrega,
                      activeColor: _verde,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      title: const Text(
                        'Alertas de entrega',
                        style: TextStyle(
                          color: _texto,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      subtitle: const Text(
                        'Avise quando o entregador sair da cozinha e estiver chegando.',
                        style: TextStyle(
                          color: _textoSuave,
                          fontSize: 12,
                          height: 1.3,
                        ),
                      ),
                      onChanged: (v) {
                        HapticFeedback.selectionClick();
                        estado.notifAlertasEntrega = v;
                      },
                    ),
                    const Divider(height: 1, color: _borda),
                    SwitchListTile.adaptive(
                      value: estado.notifOfertas,
                      activeColor: _verde,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      title: const Text(
                        'Ofertas do dia',
                        style: TextStyle(
                          color: _texto,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      subtitle: const Text(
                        'Novidades do fogão a lenha, frete grátis e cupons promocionais.',
                        style: TextStyle(
                          color: _textoSuave,
                          fontSize: 12,
                          height: 1.3,
                        ),
                      ),
                      onChanged: (v) {
                        HapticFeedback.selectionClick();
                        estado.notifOfertas = v;
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Suas preferências ficam salvas automaticamente neste dispositivo.',
                textAlign: TextAlign.center,
                style: TextStyle(color: _textoSuave, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _abrirSheetSobreCozinha(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetCtx) => Container(
        decoration: const BoxDecoration(
          color: _creme,
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
        padding: EdgeInsets.fromLTRB(
          20,
          12,
          20,
          MediaQuery.of(sheetCtx).padding.bottom + 20,
        ),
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
                  color: _borda,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            Row(
              children: [
                const Icon(
                  Icons.storefront_rounded,
                  color: _verde,
                  size: 22,
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Sobre a Cozinha',
                    style: TextStyle(
                      color: _verde,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(sheetCtx).pop(),
                  icon: const Icon(Icons.close_rounded, color: _textoSuave),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: _borda),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Sabor Local • Cozinha Artesanal',
                    style: TextStyle(
                      color: _verde,
                      fontSize: 15.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Comida mineira feita na hora com tempero caseiro, ingredientes selecionados e entrega quentinha direto para sua mesa.',
                    style: TextStyle(
                      color: _textoSuave,
                      fontSize: 12.5,
                      height: 1.4,
                    ),
                  ),
                  Divider(height: 22, color: _borda),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.location_on_rounded,
                        color: _terracota,
                        size: 18,
                      ),
                      SizedBox(width: 9),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Endereço da cozinha',
                              style: TextStyle(
                                color: _verde,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              _enderecoCozinha,
                              style: TextStyle(
                                color: _texto,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.schedule_rounded,
                        color: _verde,
                        size: 18,
                      ),
                      SizedBox(width: 9),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Horário de funcionamento',
                              style: TextStyle(
                                color: _verde,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Seg a Dom, 11h às 23h',
                              style: TextStyle(
                                color: _texto,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.two_wheeler_rounded,
                        color: _dourado,
                        size: 18,
                      ),
                      SizedBox(width: 9),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Tempo médio de entrega',
                              style: TextStyle(
                                color: _verde,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              '25 a 35 min • Frete grátis acima de R\$ 59,90',
                              style: TextStyle(
                                color: _texto,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 48,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: _verde,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () async {
                  await Clipboard.setData(
                    const ClipboardData(text: _enderecoCozinha),
                  );
                  if (!sheetCtx.mounted) return;
                  Navigator.of(sheetCtx).pop();
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        backgroundColor: _verde,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        content: const Text(
                          'Endereço copiado: Rua Cubatão, 726 — Paraíso!',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    );
                },
                icon: const Icon(Icons.copy_rounded, size: 17),
                label: const Text(
                  'Copiar endereço',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _abrirSheetAjudaSuporte(BuildContext context) async {
    const faqs = <Map<String, String>>[
      {
        'p': 'Como funciona a entrega grátis?',
        'r':
            'Pedidos a partir de R\$ 59,90 ganham entrega grátis automaticamente no carrinho e no checkout.',
      },
      {
        'p': 'Quais formas de pagamento são aceitas?',
        'r':
            'Aceitamos Pix com confirmação instantânea e cartões de crédito ou débito cadastrados em Pagamento.',
      },
      {
        'p': 'Onde fica a cozinha do Sabor Local?',
        'r':
            'Nossa cozinha fica na Rua Cubatão, 726 — Paraíso, São Paulo - SP, funcionando todos os dias das 11h às 23h.',
      },
      {
        'p': 'Preciso de ajuda com um pedido em andamento',
        'r':
            'Abra o rastreio do pedido para falar pelo Chat com o entregador ou toque no botão de WhatsApp acima.',
      },
    ];

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetCtx) => Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(sheetCtx).size.height * 0.85,
        ),
        decoration: const BoxDecoration(
          color: _creme,
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
        padding: EdgeInsets.fromLTRB(
          18,
          12,
          18,
          MediaQuery.of(sheetCtx).padding.bottom + 18,
        ),
        child: SingleChildScrollView(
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
                    color: _borda,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              Row(
                children: [
                  const Icon(
                    Icons.support_agent_rounded,
                    color: _verde,
                    size: 22,
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Ajuda e Suporte',
                      style: TextStyle(
                        color: _verde,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(sheetCtx).pop(),
                    icon: const Icon(Icons.close_rounded, color: _textoSuave),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: _borda),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.storefront_rounded, color: _verde, size: 20),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Atendimento Sabor Local',
                            style: TextStyle(
                              color: _verde,
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Rua Cubatão, 726 — Paraíso, São Paulo - SP\nSuporte: (11) 96207-4458 • Seg a Dom, das 11h às 23h',
                      style: TextStyle(
                        color: _textoSuave,
                        fontSize: 12.5,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 44,
                            child: FilledButton.icon(
                              onPressed: () async {
                                final msg = Uri.encodeComponent(
                                  'Olá! Preciso de ajuda com um pedido no app Sabor Local.',
                                );
                                await launchURL(
                                  'https://wa.me/5511962074458?text=$msg',
                                );
                              },
                              style: FilledButton.styleFrom(
                                backgroundColor: _verdeSucesso,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              icon: const Icon(Icons.chat_rounded, size: 17),
                              label: const Text(
                                'Falar no WhatsApp',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          height: 44,
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              await Clipboard.setData(
                                const ClipboardData(text: '(11) 96207-4458'),
                              );
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context)
                                ..hideCurrentSnackBar()
                                ..showSnackBar(
                                  SnackBar(
                                    backgroundColor: _verde,
                                    behavior: SnackBarBehavior.floating,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    content: const Text(
                                      'Telefone (11) 96207-4458 copiado!',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                );
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: _verde,
                              side: const BorderSide(color: _verde),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            icon: const Icon(Icons.copy_rounded, size: 16),
                            label: const Text(
                              'Copiar',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Perguntas Frequentes',
                style: TextStyle(
                  color: _terracota,
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              ...faqs.map(
                (faq) => Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: _borda),
                  ),
                  child: Theme(
                    data: Theme.of(sheetCtx).copyWith(
                      dividerColor: Colors.transparent,
                    ),
                    child: ExpansionTile(
                      tilePadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 2,
                      ),
                      childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                      iconColor: _verde,
                      collapsedIconColor: _terracota,
                      title: Text(
                        faq['p']!,
                        style: const TextStyle(
                          color: _texto,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            faq['r']!,
                            style: const TextStyle(
                              color: _textoSuave,
                              fontSize: 12.5,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmarESair(BuildContext context) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dlgCtx) => AlertDialog(
        backgroundColor: _cremeSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        title: const Text(
          'Sair da conta?',
          style: TextStyle(
            color: _verde,
            fontWeight: FontWeight.w800,
          ),
        ),
        content: const Text(
          'Você precisará entrar novamente com seu e-mail e senha para fazer novos pedidos.',
          style: TextStyle(color: _textoSuave),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dlgCtx).pop(false),
            child: const Text(
              'Cancelar',
              style: TextStyle(
                color: _textoSuave,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: _terracota,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(dlgCtx).pop(true),
            child: const Text(
              'Sair',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
    if (confirmar != true || !context.mounted) return;
    await limparSessaoAppState(context, true);
    if (!context.mounted) return;
    GoRouter.of(context).prepareAuthEvent();
    await authManager.signOut();
    if (!context.mounted) return;
    GoRouter.of(context).clearRedirectLocation();
    context.goNamedAuth('LoginPage', context.mounted);
  }

  Widget _tileAtalhoGrid({
    required IconData icone,
    required String label,
    required VoidCallback onTap,
    Color? corIcone,
    int? contador,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: _cremeSurface,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      icone,
                      color: corIcone ?? _verde,
                      size: 22,
                    ),
                  ),
                  if (contador != null && contador > 0)
                    Positioned(
                      right: -4,
                      top: -4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5.5,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: _vermelho,
                          borderRadius: BorderRadius.circular(99),
                          border: Border.all(color: Colors.white, width: 1.5),
                        ),
                        child: Text(
                          '$contador',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w900,
                            height: 1.0,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 7),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: _texto,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  height: 1.15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _linhaOperacional({
    required IconData icone,
    required String titulo,
    required VoidCallback onTap,
    String? subtitulo,
    Color? corIcone,
    Color? corTitulo,
    bool ultimo = false,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 14),
          decoration: BoxDecoration(
            border: ultimo
                ? null
                : const Border(bottom: BorderSide(color: _borda)),
          ),
          child: Row(
            children: [
              Icon(icone, color: corIcone ?? _verde, size: 22),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titulo,
                      style: TextStyle(
                        color: corTitulo ?? _texto,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (subtitulo != null && subtitulo.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitulo,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: _textoSuave,
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: corTitulo ?? _textoSuave,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _cardFidelidade(BuildContext context, FFAppState estado) {
    final qtdPedidos =
        estado.qtdPedidosConcluidosFidelidade(uidAtual: currentUserUid);
    final jaResgatouCiclo = estado.cuponsUtilizados
        .any((c) => c.trim().toUpperCase() == 'FIDELIDADE65');
    final int pedidosCiclo = jaResgatouCiclo
        ? (qtdPedidos % 10)
        : qtdPedidos.clamp(0, 10);
    final bool metaAtingida = !jaResgatouCiclo && qtdPedidos >= 10;
    final double progresso = (pedidosCiclo / 10.0).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1B3B1A), Color(0xFF254E24)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _verde.withValues(alpha: 0.16),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: _dourado.withValues(alpha: 0.20),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.workspace_premium_rounded,
                  color: _dourado,
                  size: 19,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Fidelidade',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 1),
                    Text(
                      'Complete 10 pedidos e ganhe 65% de desconto',
                      style: TextStyle(
                        color: Color(0xD9FFFFFF),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                        height: 1.25,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$pedidosCiclo/10 pedidos',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              Text(
                metaAtingida ? 'Prêmio liberado!' : '65% OFF',
                style: const TextStyle(
                  color: _dourado,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: progresso > 0 ? progresso : 0.04,
              minHeight: 6.5,
              backgroundColor: Colors.white.withValues(alpha: 0.18),
              valueColor: const AlwaysStoppedAnimation<Color>(_dourado),
            ),
          ),
          if (metaAtingida) ...[
            const SizedBox(height: 12),
            SizedBox(
              height: 40,
              child: FilledButton.icon(
                onPressed: () {
                  if (estado.vibracaoESons) {
                    HapticFeedback.mediumImpact();
                  }
                  estado.update(() {
                    estado.cupomCodigo = 'FIDELIDADE65';
                    estado.cupomPercentual = 65.0;
                  });
                  _executarAcao(context, (ctx) {
                    ScaffoldMessenger.of(ctx)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(
                          backgroundColor: _verde,
                          behavior: SnackBarBehavior.floating,
                          duration: const Duration(milliseconds: 2800),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          content: const Text(
                            'Cupom FIDELIDADE65 (65% OFF) aplicado na sua sacola!',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      );
                    if (estado.carrinhoItens.isNotEmpty) {
                      ctx.pushNamed('carrinho');
                    } else {
                      ctx.goNamed('cardapio');
                    }
                  });
                },
                style: FilledButton.styleFrom(
                  backgroundColor: _dourado,
                  foregroundColor: _verde,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                icon: const Icon(Icons.card_giftcard_rounded, size: 17),
                label: const Text(
                  'Resgatar 65% OFF',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final estado = FFAppState();
    PerfilUsuarioService.sincronizarPerfilXano();

    return AnimatedBuilder(
      animation: estado,
      builder: (context, _) {
        final nomeReal = estado.nomeCompletoReal;
        final emailLimpo = estado.usuarioEmail.trim();
        final nomeExibicao = nomeReal.isNotEmpty
            ? nomeReal
            : (emailLimpo.contains('@')
                ? emailLimpo.split('@').first
                : 'Minha conta');
        final subtituloConta =
            emailLimpo.isNotEmpty ? emailLimpo : 'Conta Sabor Local';
        final telefoneLimpo = estado.usuarioTelefone.trim();
        final qtdFav = estado.favoritosIds.length;

        // Grade principal 3x2: 6 atalhos 100% locais e funcionais sem "caixa dentro de caixa"
        final atalhos = <Map<String, dynamic>>[
          {
            'icone': Icons.receipt_long_rounded,
            'label': 'Pedidos',
            'cor': _verde,
            'acao': (BuildContext ctx) => ctx.goNamed('MeusPedidos'),
          },
          {
            'icone': Icons.favorite_outline_rounded,
            'label': 'Favoritos',
            'cor': _vermelho,
            'contador': qtdFav,
            'acao': (BuildContext ctx) => _abrirSheetFavoritos(ctx),
          },
          {
            'icone': Icons.location_on_outlined,
            'label': 'Endereços',
            'cor': _verde,
            'acao': (BuildContext ctx) =>
                ctx.pushNamed('CadastroEnderecoPage'),
          },
          {
            'icone': Icons.credit_card_outlined,
            'label': 'Pagamento',
            'cor': _verde,
            'acao': (BuildContext ctx) => ctx.pushNamed(
                  'Pagamento',
                  queryParameters: {
                    'apenasCadastro': serializeParam(true, ParamType.bool),
                  }.withoutNulls,
                ),
          },
          {
            'icone': Icons.local_offer_outlined,
            'label': 'Cupons',
            'cor': _dourado,
            'acao': (BuildContext ctx) => ctx.pushNamed('cupons'),
          },
          {
            'icone': Icons.notifications_outlined,
            'label': 'Notificações',
            'cor': _verde,
            'acao': (BuildContext ctx) => _abrirSheetNotificacoes(ctx),
          },
        ];

        final Widget conteudoScroll = SingleChildScrollView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          padding: EdgeInsets.fromLTRB(
            16,
            emDrawer ? 12 : 16,
            16,
            emDrawer ? 18 : 116,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (emDrawer) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Minha conta',
                      style: TextStyle(
                        color: _textoSuave,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.2,
                      ),
                    ),
                    Material(
                      color: const Color(0xFFF6F7F9),
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => Navigator.of(context).maybePop(),
                        child: const SizedBox(
                          width: 34,
                          height: 34,
                          child: Icon(
                            Icons.close_rounded,
                            color: _textoSuave,
                            size: 19,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
              // 1. Cabeçalho do usuário com foto da galeria tocável + nome real + telefone
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: emDrawer ? 4 : 14,
                  vertical: emDrawer ? 8 : 14,
                ),
                decoration: emDrawer
                    ? null
                    : BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () =>
                          PerfilUsuarioService.escolherESalvarFotoPerfil(
                        context,
                      ),
                      child: const AvatarPerfilSaborMineiro(
                        tamanho: 54,
                        corFundo: _verde,
                        mostrarIconeCamera: true,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => _executarAcao(
                          context,
                          (ctx) => abrirEditarPerfil(ctx),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      nomeExibicao,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: _texto,
                                        fontSize: 17,
                                        fontWeight: FontWeight.w800,
                                        height: 1.15,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  const Icon(
                                    Icons.chevron_right_rounded,
                                    color: _textoSuave,
                                    size: 20,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                subtituloConta,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: _textoSuave,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Row(
                                children: [
                                  Icon(
                                    Icons.phone_outlined,
                                    size: 13,
                                    color: telefoneLimpo.isNotEmpty
                                        ? _textoSuave
                                        : _verde,
                                  ),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      telefoneLimpo.isNotEmpty
                                          ? telefoneLimpo
                                          : 'Adicionar telefone / WhatsApp',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: telefoneLimpo.isNotEmpty
                                            ? _textoSuave
                                            : _verde,
                                        fontSize: 12,
                                        fontWeight: telefoneLimpo.isNotEmpty
                                            ? FontWeight.w500
                                            : FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 8),

              // Atalho rápido para alterar a foto de perfil pela galeria do iPhone
              Material(
                color: _creme,
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () =>
                      PerfilUsuarioService.escolherESalvarFotoPerfil(context),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 9,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.photo_camera_outlined,
                          size: 16,
                          color: _verde,
                        ),
                        SizedBox(width: 7),
                        Text(
                          'Alterar foto de perfil',
                          style: TextStyle(
                            color: _verde,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // 1B. Card de Fidelidade (10 pedidos = 65% OFF)
              _cardFidelidade(context, estado),

              const SizedBox(height: 14),
              const Divider(height: 1, color: _borda),
              const SizedBox(height: 10),

              // 2. Grade limpa 3x2 com ícones diretos
              Container(
                padding: emDrawer
                    ? EdgeInsets.zero
                    : const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                decoration: emDrawer
                    ? null
                    : BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.zero,
                  itemCount: atalhos.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 6,
                    crossAxisSpacing: 8,
                    childAspectRatio: 1.02,
                  ),
                  itemBuilder: (ctx, i) {
                    final item = atalhos[i];
                    return _tileAtalhoGrid(
                      icone: item['icone'] as IconData,
                      label: item['label'] as String,
                      corIcone: item['cor'] as Color?,
                      contador: item['contador'] as int?,
                      onTap: () => _executarAcao(
                        context,
                        item['acao'] as void Function(BuildContext),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 14),
              const Divider(height: 1, color: _borda),
              const SizedBox(height: 14),

              // 2B. Preferências do App (switches funcionais salvos localmente)
              const Padding(
                padding: EdgeInsets.only(left: 4, bottom: 6),
                child: Text(
                  'PREFERÊNCIAS DO APP',
                  style: TextStyle(
                    color: _textoSuave,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: emDrawer ? _creme : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    SwitchListTile.adaptive(
                      value: estado.notifStatusPedido,
                      activeColor: _verde,
                      dense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 2,
                      ),
                      secondary: const Icon(
                        Icons.notifications_active_outlined,
                        color: _verde,
                        size: 20,
                      ),
                      title: const Text(
                        'Notificações de status do pedido',
                        style: TextStyle(
                          color: _texto,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      onChanged: (v) {
                        if (estado.vibracaoESons) {
                          HapticFeedback.selectionClick();
                        }
                        estado.notifStatusPedido = v;
                      },
                    ),
                    const Divider(height: 1, indent: 12, endIndent: 12, color: _borda),
                    SwitchListTile.adaptive(
                      value: estado.vibracaoESons,
                      activeColor: _verde,
                      dense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 2,
                      ),
                      secondary: const Icon(
                        Icons.vibration_rounded,
                        color: _verde,
                        size: 20,
                      ),
                      title: const Text(
                        'Vibração e sons do app',
                        style: TextStyle(
                          color: _texto,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      onChanged: (v) {
                        if (v) HapticFeedback.lightImpact();
                        estado.vibracaoESons = v;
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),
              const Divider(height: 1, color: _borda),
              const SizedBox(height: 14),

              // 3. Seção "Sabor Mineiro" com divisórias finas #ECEEF2
              const Padding(
                padding: EdgeInsets.only(left: 4, bottom: 6),
                child: Text(
                  'SABOR LOCAL',
                  style: TextStyle(
                    color: _textoSuave,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              Container(
                padding: emDrawer
                    ? EdgeInsets.zero
                    : const EdgeInsets.symmetric(horizontal: 12),
                decoration: emDrawer
                    ? null
                    : BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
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
                    _linhaOperacional(
                      icone: Icons.storefront_outlined,
                      corIcone: _verde,
                      titulo: 'Sobre a Cozinha',
                      subtitulo: 'Rua Cubatão, 726 • Seg a Dom, 11h às 23h',
                      onTap: () => _executarAcao(
                        context,
                        (ctx) => _abrirSheetSobreCozinha(ctx),
                      ),
                    ),
                    _linhaOperacional(
                      icone: Icons.support_agent_outlined,
                      corIcone: _verde,
                      titulo: 'Ajuda e Suporte',
                      subtitulo: 'WhatsApp da loja e perguntas frequentes',
                      onTap: () => _executarAcao(
                        context,
                        (ctx) => _abrirSheetAjudaSuporte(ctx),
                      ),
                    ),
                    _linhaOperacional(
                      icone: Icons.logout_rounded,
                      corIcone: _vermelho,
                      corTitulo: _vermelho,
                      titulo: 'Sair da conta',
                      subtitulo: 'Encerrar sessão neste dispositivo',
                      ultimo: true,
                      onTap: () => _executarAcao(
                        context,
                        (ctx) => _confirmarESair(ctx),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );

        return Container(
          color: emDrawer ? Colors.white : _creme,
          child: conteudoScroll,
        );
      },
    );
  }
}
