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

import 'dart:async';
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:http/http.dart' as http;
import '/auth/custom_auth/auth_util.dart';
import '/backend/api_requests/api_calls.dart';
import '/services/entrega_calculator.dart';

/// Carrossel flutuante estilo Keeta posicionado logo acima da barra inferior da Home
/// suportando múltiplos pedidos ativos em andamento com deslize horizontal.
class PedidoAtivoFlutuanteKeeta extends StatefulWidget {
  const PedidoAtivoFlutuanteKeeta({
    super.key,
    this.width,
  });

  final double? width;

  @override
  State<PedidoAtivoFlutuanteKeeta> createState() =>
      _PedidoAtivoFlutuanteKeetaState();
}

class _PedidoAtivoFlutuanteKeetaState extends State<PedidoAtivoFlutuanteKeeta> {
  static const Color _verde = Color(0xFF1B3B1A);
  static const Color _verdeSucesso = Color(0xFF1F7A3A);
  static const Color _dourado = Color(0xFFE89B25);
  static const Color _borda = Color(0xFFECEEF2);
  static const Color _texto = Color(0xFF111827);
  static const Color _textoSuave = Color(0xFF6B7280);

  Timer? _tickTimer;
  late final PageController _pageController;
  int _paginaAtual = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 1.0);
    _tickTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (FFAppState().pedidosAtivos.isNotEmpty) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _tickTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _abrirRastreio(
    BuildContext context,
    Map<String, dynamic> ativo,
    String statusAtual,
    bool entregue,
  ) {
    HapticFeedback.lightImpact();
    final estado = FFAppState();
    final tsMs = FFAppState.parseDataHoraPedidoMs(
      ativo['timestamp'] ?? ativo['timestampInicio'],
    );
    final criadoDt = tsMs > 0
        ? DateTime.fromMillisecondsSinceEpoch(tsMs)
        : DateTime.now();
    final tempoEst = (ativo['tempoEstimadoMinutos'] is num)
        ? (ativo['tempoEstimadoMinutos'] as num).toInt()
        : estado.entregaTempoMinutos;
    final numero =
        (ativo['id'] ?? ativo['pedidoId'] ?? '').toString().trim();
    final resumo = (ativo['itensResumo'] ?? '').toString().trim();
    final dataHora = (ativo['dataHora'] ?? '').toString().trim();
    final totalDouble = double.tryParse(
      (ativo['valorTotal'] ?? ativo['total'] ?? '').toString(),
    );
    final latSalva = ativo['clienteLat'];
    final lngSalva = ativo['clienteLng'];
    final destLat = (latSalva is num && latSalva != 0)
        ? latSalva.toDouble()
        : (estado.entregaDestinoLat ?? -23.5614);
    final destLng = (lngSalva is num && lngSalva != 0)
        ? lngSalva.toDouble()
        : (estado.entregaDestinoLng ?? -46.6559);

    context.pushNamed(
      'RastreioPedido',
      queryParameters: {
        'restauranteLatLng': serializeParam(
          LatLng(-23.5756, -46.6423),
          ParamType.LatLng,
        ),
        'clienteLatLng': serializeParam(
          LatLng(destLat, destLng),
          ParamType.LatLng,
        ),
        'pedidoCriadoEm': serializeParam(
          criadoDt,
          ParamType.DateTime,
        ),
        'tempoEstimadoMinutos': serializeParam(
          tempoEst,
          ParamType.int,
        ),
        if (numero.isNotEmpty)
          'pedidoId': serializeParam(
            numero,
            ParamType.String,
          ),
        'status': serializeParam(
          statusAtual,
          ParamType.String,
        ),
        'isEntregue': serializeParam(
          entregue,
          ParamType.bool,
        ),
        'isPedidoAtivo': serializeParam(
          !entregue,
          ParamType.bool,
        ),
        if (dataHora.isNotEmpty)
          'dataHora': serializeParam(
            dataHora,
            ParamType.String,
          ),
        if (totalDouble != null && totalDouble > 0)
          'valorTotal': serializeParam(
            totalDouble,
            ParamType.double,
          ),
        if (resumo.isNotEmpty)
          'resumoItens': serializeParam(
            resumo,
            ParamType.String,
          ),
      }.withoutNulls,
    );
  }

  Widget _construirSlidePedido(
    BuildContext context,
    FFAppState estado,
    Map<String, dynamic> ativo,
  ) {
    final crono = estado.calcularCronometroDoMapa(ativo);
    final bool entregue = crono.entregue;
    final bool aguardandoCodigo = crono.aguardandoCodigo;
    final bool emRota = !entregue && crono.etapa >= 2;
    final int etapa = crono.etapa;

    final String tituloStatus = entregue
        ? 'Pedido entregue!'
        : (aguardandoCodigo
            ? crono.tituloStatus
            : '${crono.tituloStatus} • ${crono.minutosRestantes} min');

    final String pedidoId =
        (ativo['id'] ?? ativo['pedidoId'] ?? '').toString().trim();
    final String codigoEntrega = crono.codigoEntrega;
    final String itensResumo =
        (ativo['itensResumo'] ?? '').toString().trim();

    final String linhaMeta = entregue
        ? (itensResumo.isNotEmpty
            ? '$pedidoId • $itensResumo'
            : '$pedidoId • Bom apetite!')
        : (aguardandoCodigo
            ? '$pedidoId • Confirme o código'
            : (crono.avisoDemora != null
                ? '$pedidoId • Trânsito • ${crono.previsaoHoraTexto}'
                : '$pedidoId • Prev. ${crono.previsaoHoraTexto}'));

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () =>
              _abrirRastreio(context, ativo, crono.tituloStatus, entregue),
          borderRadius: BorderRadius.circular(18),
          child: Container(
            width: widget.width ?? double.infinity,
            padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: entregue
                  ? Border.all(
                      color: _verdeSucesso.withValues(alpha: 0.35),
                      width: 1.0,
                    )
                  : (aguardandoCodigo
                      ? Border.all(color: _dourado, width: 1.3)
                      : Border.all(color: _borda, width: 0.8)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Ícone compacto animado (cozinha / moto / check)
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: entregue
                            ? _verdeSucesso
                            : (emRota
                                ? _verde
                                : _dourado.withValues(alpha: 0.22)),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: entregue
                              ? _verdeSucesso
                              : (emRota
                                  ? _dourado
                                  : _dourado.withValues(alpha: 0.7)),
                          width: 1.5,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        entregue
                            ? Icons.check_rounded
                            : (aguardandoCodigo
                                ? Icons.vpn_key_rounded
                                : (emRota
                                    ? Icons.two_wheeler_rounded
                                    : Icons.soup_kitchen_rounded)),
                        size: 18,
                        color: entregue
                            ? Colors.white
                            : (emRota ? _dourado : _verde),
                      )
                          .animate(
                            key: ValueKey('keeta_icon_${pedidoId}_$etapa'),
                            onPlay: (c) {
                              if (!entregue) c.repeat(reverse: true);
                            },
                          )
                          .moveX(
                            begin: (emRota && !aguardandoCodigo) ? -2.0 : 0,
                            end: (emRota && !aguardandoCodigo) ? 2.0 : 0,
                            duration: 700.ms,
                            curve: Curves.easeInOut,
                          )
                          .scale(
                            begin: const Offset(0.94, 0.94),
                            end: const Offset(1.06, 1.06),
                            duration: 850.ms,
                            curve: Curves.easeInOut,
                          ),
                    ),
                    const SizedBox(width: 9),
                    // Linha 1: status + minutos restantes com largura total (sem corte)
                    // Linha 2: #SM-XXXX • Prev. HH:mm + pílula Cód. XXXX
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              if (!entregue) ...[
                                Container(
                                  width: 7,
                                  height: 7,
                                  decoration: BoxDecoration(
                                    color:
                                        emRota ? _verdeSucesso : _dourado,
                                    shape: BoxShape.circle,
                                  ),
                                )
                                    .animate(
                                      onPlay: (c) => c.repeat(reverse: true),
                                    )
                                    .fade(
                                      begin: 0.35,
                                      end: 1.0,
                                      duration: 750.ms,
                                    ),
                                const SizedBox(width: 5),
                              ],
                              Expanded(
                                child: Text(
                                  tituloStatus,
                                  maxLines: 1,
                                  softWrap: false,
                                  overflow: TextOverflow.fade,
                                  style: TextStyle(
                                    color: entregue ? _verdeSucesso : _verde,
                                    fontSize: 12.8,
                                    fontWeight: FontWeight.w900,
                                    height: 1.15,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  linhaMeta,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: crono.avisoDemora != null
                                        ? const Color(0xFFB45309)
                                        : _textoSuave,
                                    fontSize: 11.2,
                                    fontWeight: FontWeight.w700,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ),
                              if (!entregue && codigoEntrega.isNotEmpty) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 1.5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _dourado.withValues(alpha: 0.18),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(
                                      color: _dourado.withValues(alpha: 0.55),
                                      width: 0.8,
                                    ),
                                  ),
                                  child: Text(
                                    'Cód. $codigoEntrega',
                                    style: const TextStyle(
                                      color: _verde,
                                      fontSize: 10.2,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 0.2,
                                      fontFeatures: [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Ação direita: Mapa > (ativo) ou X (entregue)
                    if (entregue)
                      Material(
                        color: const Color(0xFFF3EEE3),
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () {
                            HapticFeedback.selectionClick();
                            estado.removerPedidoAtivo(pedidoId);
                          },
                          child: const SizedBox(
                            width: 34,
                            height: 34,
                            child: Icon(
                              Icons.close_rounded,
                              color: _texto,
                              size: 17,
                            ),
                          ),
                        ),
                      )
                    else
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: _verde,
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Mapa',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11.2,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(width: 1),
                            Icon(
                              Icons.chevron_right_rounded,
                              color: _dourado,
                              size: 15,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 9),
                BarraProgressoEntregaKeeta(
                  etapaAtual: etapa,
                  progressoEmRota: crono.progressoRota,
                  sobreFundoEscuro: false,
                  mostrarRotulos: true,
                  alturaBarra: 4.5,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final estado = FFAppState();
    return AnimatedBuilder(
      animation: estado,
      builder: (context, _) {
        final listaAtivos = estado.pedidosAtivos;
        if (listaAtivos.isEmpty) return const SizedBox.shrink();

        final int totalSlides = listaAtivos.length;
        final int paginaSegura = _paginaAtual.clamp(0, totalSlides - 1);
        if (paginaSegura != _paginaAtual) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            setState(() => _paginaAtual = paginaSegura);
            if (_pageController.hasClients) {
              _pageController.jumpToPage(paginaSegura);
            }
          });
        }

        return RepaintBoundary(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: 110,
                  child: PageView.builder(
                    controller: _pageController,
                    scrollDirection: Axis.horizontal,
                    physics: totalSlides > 1
                        ? const BouncingScrollPhysics()
                        : const NeverScrollableScrollPhysics(),
                    itemCount: totalSlides,
                    onPageChanged: (idx) {
                      if (idx != _paginaAtual) {
                        HapticFeedback.selectionClick();
                        setState(() => _paginaAtual = idx);
                      }
                    },
                    itemBuilder: (ctx, idx) => _construirSlidePedido(
                      ctx,
                      estado,
                      listaAtivos[idx],
                    ),
                  ),
                ),
                if (totalSlides > 1) ...[
                  const SizedBox(height: 5),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.94),
                          borderRadius: BorderRadius.circular(99),
                          border: Border.all(color: _borda, width: 0.8),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ...List.generate(totalSlides, (i) {
                              final ativo = i == paginaSegura;
                              return AnimatedContainer(
                                duration: const Duration(milliseconds: 220),
                                curve: Curves.easeOutCubic,
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 2.5),
                                width: ativo ? 14 : 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: ativo
                                      ? _verde
                                      : const Color(0xFFD1D5DB),
                                  borderRadius: BorderRadius.circular(99),
                                ),
                              );
                            }),
                            const SizedBox(width: 6),
                            Text(
                              '${paginaSegura + 1}/$totalSlides',
                              style: const TextStyle(
                                color: _verde,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            )
                .animate()
                .fadeIn(
                  duration: 240.ms,
                  curve: const Cubic(0.23, 1, 0.32, 1),
                )
                .slideY(
                  begin: 0.14,
                  end: 0,
                  duration: 240.ms,
                  curve: const Cubic(0.23, 1, 0.32, 1),
                ),
          ),
        );
      },
    );
  }
}

class SacolaFlutuanteSaborMineiro extends StatelessWidget {
  const SacolaFlutuanteSaborMineiro({
    super.key,
    this.width,
    this.height,
  });

  final double? width;
  final double? height;

  static const int metaFreteGratisCentavos = 5990;
  static const Color _verde = Color(0xFF1B3B1A);
  static const Color _verdeEscuro = Color(0xFF132A12);
  static const Color _verdeSucesso = Color(0xFF1F7A3A);
  static const Color _dourado = Color(0xFFE89B25);
  static const Color _creme = Color(0xFFFAF6EE);

  static String formatarCentavos(int centavos) {
    final c = centavos < 0 ? 0 : centavos;
    final reais = c ~/ 100;
    final resto = (c % 100).toString().padLeft(2, '0');
    return 'R\$ $reais,$resto';
  }

  @override
  Widget build(BuildContext context) {
    final estado = FFAppState();
    return AnimatedBuilder(
      animation: estado,
      builder: (context, _) {
        final itens = estado.carrinhoItens.whereType<Map>().toList();
        if (itens.isEmpty) {
          return const SizedBox.shrink();
        }

        int totalQtd = 0;
        int subtotalCentavos = 0;
        for (final item in itens) {
          final q = (item['quantidade'] as int?) ?? 1;
          final p = (item['precoCentavos'] as int?) ?? 0;
          totalQtd += q;
          subtotalCentavos += p * q;
        }
        if (totalQtd <= 0) {
          return const SizedBox.shrink();
        }

        final faltam = (metaFreteGratisCentavos - subtotalCentavos)
            .clamp(0, metaFreteGratisCentavos);
        final ganhouFrete = faltam == 0;
        final progresso =
            (subtotalCentavos / metaFreteGratisCentavos).clamp(0.0, 1.0);

        return RepaintBoundary(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  HapticFeedback.lightImpact();
                  context.pushNamed('carrinho');
                },
                borderRadius: BorderRadius.circular(20),
              child: Container(
                width: width ?? double.infinity,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [_verde, _verdeEscuro],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: ganhouFrete
                        ? _dourado.withOpacity(0.85)
                        : Colors.white.withOpacity(0.16),
                    width: 1.2,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x3D1B3B1A),
                      blurRadius: 18,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Faixa gamificada de frete grátis
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(14, 7, 14, 6),
                      decoration: BoxDecoration(
                        color: ganhouFrete
                            ? _verdeSucesso.withOpacity(0.38)
                            : Colors.black.withOpacity(0.20),
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(19),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Icon(
                                estado.entregaForaDeArea
                                    ? Icons.location_off_rounded
                                    : (ganhouFrete
                                        ? Icons.verified_rounded
                                        : Icons.two_wheeler_rounded),
                                size: 14,
                                color: estado.entregaForaDeArea
                                    ? const Color(0xFFFCA5A5)
                                    : _dourado,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  estado.entregaForaDeArea
                                      ? 'Endereço fora da área de entrega (máx. 25 km)'
                                      : (ganhouFrete
                                          ? 'Parabéns! Você ganhou entrega grátis'
                                          : 'Faltam ${formatarCentavos(faltam)} para ganhar entrega grátis'),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: _creme,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(99),
                            child: TweenAnimationBuilder<double>(
                              tween: Tween<double>(begin: 0, end: progresso),
                              duration: const Duration(milliseconds: 350),
                              curve: Curves.easeOutCubic,
                              builder: (context, val, _) =>
                                  LinearProgressIndicator(
                                value: val,
                                minHeight: 4,
                                backgroundColor: Colors.white.withOpacity(0.18),
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  ganhouFrete
                                      ? const Color(0xFF5CE080)
                                      : _dourado,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Linha principal da sacola
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 10, 12, 10),
                      child: Row(
                        children: [
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.14),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.shopping_bag_rounded,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                              Positioned(
                                right: -4,
                                top: -4,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _dourado,
                                    borderRadius: BorderRadius.circular(99),
                                    border: Border.all(
                                      color: _verde,
                                      width: 1.5,
                                    ),
                                  ),
                                  child: Text(
                                    '$totalQtd',
                                    style: const TextStyle(
                                      color: _verde,
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  ganhouFrete
                                      ? 'Subtotal • Frete Grátis'
                                      : 'Subtotal sem entrega',
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.78),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Text(
                                  formatarCentavos(subtotalCentavos),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w900,
                                    height: 1.15,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 9,
                            ),
                            decoration: BoxDecoration(
                              color: _dourado,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Ver sacola',
                                  style: TextStyle(
                                    color: _verde,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                SizedBox(width: 4),
                                Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  size: 12,
                                  color: _verde,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          )
              .animate()
              .fadeIn(duration: 220.ms, curve: const Cubic(0.23, 1, 0.32, 1))
              .slideY(
                  begin: 0.16, end: 0, curve: const Cubic(0.23, 1, 0.32, 1)),
          ),
        );
      },
    );
  }
}

class CabecalhoEnderecoHomeSaborMineiro extends StatefulWidget {
  const CabecalhoEnderecoHomeSaborMineiro({
    super.key,
    this.width,
    this.buscaController,
    this.onBuscaChanged,
    this.onAbrirMenuPerfil,
  });

  final double? width;
  final TextEditingController? buscaController;
  final VoidCallback? onBuscaChanged;
  final VoidCallback? onAbrirMenuPerfil;

  @override
  State<CabecalhoEnderecoHomeSaborMineiro> createState() =>
      _CabecalhoEnderecoHomeSaborMineiroState();
}

class _CabecalhoEnderecoHomeSaborMineiroState
    extends State<CabecalhoEnderecoHomeSaborMineiro> {
  static const Color _verde = Color(0xFF1B3B1A);
  static const Color _verdeEscuro = Color(0xFF142E13);
  static const Color _terracota = Color(0xFF1B3B1A);
  static const Color _dourado = Color(0xFFE89B25);
  static const Color _creme = Color(0xFFF6F7F9);
  static const Color _cremeSurface = Color(0xFFFFFFFF);
  static const Color _borda = Color(0xFFECEEF2);
  static const Color _texto = Color(0xFF111827);
  static const Color _textoSuave = Color(0xFF6B7280);

  TextEditingController? _buscaInterno;

  TextEditingController get _buscaCtrl =>
      widget.buscaController ?? (_buscaInterno ??= TextEditingController());

  @override
  void initState() {
    super.initState();
    _sincronizarEnderecoRemotoSeVazio();
  }

  @override
  void dispose() {
    _buscaInterno?.dispose();
    super.dispose();
  }

  Future<void> _sincronizarEnderecoRemotoSeVazio() async {
    await sincronizarEnderecoUsuario();
  }

  Map<String, dynamic>? _enderecoAtivo(FFAppState estado) {
    final lista = estado.enderecosSalvos
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
    if (lista.isEmpty) return null;
    final padrao = lista.where((e) => e['padrao'] == true).toList();
    return padrao.isNotEmpty ? padrao.first : lista.first;
  }

  String _resumoEndereco(Map<String, dynamic>? end) {
    if (end == null) return 'Adicionar endereço';
    final rua = (end['rua'] ?? end['logradouro'] ?? '').toString().trim();
    final numStr = (end['numero'] ?? '').toString().trim();
    final bairro = (end['bairro'] ?? '').toString().trim();
    final cidade = (end['cidade'] ?? '').toString().trim();
    final uf = (end['uf'] ?? '').toString().trim();
    if (rua.isEmpty) return 'Adicionar endereço';
    final parteNum = numStr.isNotEmpty ? ', $numStr' : '';
    final complementoLocal = bairro.isNotEmpty
        ? ' • $bairro'
        : (cidade.isNotEmpty
            ? ' • $cidade${uf.isNotEmpty ? '/$uf' : ''}'
            : '');
    return '$rua$parteNum$complementoLocal';
  }

  int _totalItensSacola(FFAppState estado) {
    int total = 0;
    for (final item in estado.carrinhoItens.whereType<Map>()) {
      total += (item['quantidade'] as int?) ?? 1;
    }
    return total;
  }

  Future<void> _abrirSeletorEnderecoRapido(BuildContext context) async {
    final estado = FFAppState();
    final cepCtrl = TextEditingController();
    final ruaCtrl = TextEditingController();
    final numCtrl = TextEditingController();
    final bairroCtrl = TextEditingController();
    final compCtrl = TextEditingController();
    String cidadeViaCep = '';
    String ufViaCep = '';
    String ultimoCepBuscado = '';
    String? mensagemCep;
    bool erroCep = false;
    bool mostrarNovoForm = estado.enderecosSalvos.isEmpty;
    bool buscandoCep = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (sheetCtx, setSheetState) {
            final enderecos = estado.enderecosSalvos
                .whereType<Map>()
                .map((e) => Map<String, dynamic>.from(e))
                .toList();

            Future<void> consultarViaCep(String dig) async {
              if (dig.length != 8 || buscandoCep) return;
              ultimoCepBuscado = dig;
              setSheetState(() {
                buscandoCep = true;
                mensagemCep = null;
                erroCep = false;
              });

              String? logradouro;
              String? bairro;
              String? localidade;
              String? uf;
              bool naoEncontrado = false;

              try {
                final r = await ConsultarCEPCall.call(cep: dig)
                    .timeout(const Duration(seconds: 8));
                if (r.succeeded && r.jsonBody != null) {
                  if (ConsultarCEPCall.erro(r.jsonBody) == true) {
                    naoEncontrado = true;
                  } else {
                    logradouro = ConsultarCEPCall.logradouro(r.jsonBody);
                    bairro = ConsultarCEPCall.bairro(r.jsonBody);
                    localidade = ConsultarCEPCall.localidade(r.jsonBody);
                    uf = ConsultarCEPCall.uf(r.jsonBody);
                  }
                }
              } catch (_) {}

              // Fallback direto na API pública ViaCEP caso a chamada acima não retorne dados
              if (!naoEncontrado &&
                  (logradouro == null || logradouro.trim().isEmpty) &&
                  (localidade == null || localidade.trim().isEmpty)) {
                try {
                  final resp = await http
                      .get(Uri.https('viacep.com.br', '/ws/$dig/json/'))
                      .timeout(const Duration(seconds: 8));
                  if (resp.statusCode == 200) {
                    final decoded = jsonDecode(resp.body);
                    if (decoded is Map<String, dynamic>) {
                      if (decoded['erro'] == true ||
                          decoded['erro']?.toString() == 'true') {
                        naoEncontrado = true;
                      } else {
                        logradouro = decoded['logradouro']?.toString();
                        bairro = decoded['bairro']?.toString();
                        localidade = decoded['localidade']?.toString();
                        uf = decoded['uf']?.toString();
                      }
                    }
                  }
                } catch (_) {}
              }

              if (!sheetCtx.mounted) return;

              final temDados =
                  (logradouro?.trim().isNotEmpty ?? false) ||
                      (localidade?.trim().isNotEmpty ?? false);
              if (temDados) {
                if (logradouro != null && logradouro.trim().isNotEmpty) {
                  ruaCtrl.text = logradouro.trim();
                }
                if (bairro != null && bairro.trim().isNotEmpty) {
                  bairroCtrl.text = bairro.trim();
                }
                cidadeViaCep = (localidade ?? '').trim();
                ufViaCep = (uf ?? '').trim().toUpperCase();
                final localLabel = [
                  if (cidadeViaCep.isNotEmpty) cidadeViaCep,
                  if (ufViaCep.isNotEmpty) ufViaCep,
                ].join('/');
                setSheetState(() {
                  buscandoCep = false;
                  erroCep = false;
                  mensagemCep = localLabel.isNotEmpty
                      ? 'Endereço encontrado ($localLabel). Informe o número.'
                      : 'Endereço preenchido automaticamente.';
                });
              } else {
                setSheetState(() {
                  buscandoCep = false;
                  erroCep = true;
                  mensagemCep = naoEncontrado
                      ? 'CEP não encontrado. Preencha rua e bairro abaixo.'
                      : 'Não foi possível consultar o CEP agora. Preencha manualmente.';
                });
              }
            }

            InputDecoration dec(String label, String hint, IconData icon) =>
                InputDecoration(
                  labelText: label,
                  hintText: hint,
                  labelStyle: const TextStyle(
                    color: _textoSuave,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                  hintStyle: const TextStyle(
                    color: Color(0xFF9CA3AF),
                    fontSize: 13,
                  ),
                  prefixIcon: Icon(icon, color: _verde, size: 19),
                  filled: true,
                  fillColor: _creme,
                  isDense: true,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: _borda),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: _verde, width: 1.5),
                  ),
                );

            return Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(sheetCtx).size.height * 0.88,
              ),
              decoration: const BoxDecoration(
                color: _creme,
                borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
              ),
              padding: EdgeInsets.fromLTRB(
                16,
                12,
                16,
                MediaQuery.of(sheetCtx).viewInsets.bottom +
                    MediaQuery.of(sheetCtx).padding.bottom +
                    20,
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
                        margin: const EdgeInsets.only(bottom: 14),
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
                              Icons.location_on_rounded,
                              color: _verde,
                              size: 22,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Onde vamos entregar?',
                              style: TextStyle(
                                color: _texto,
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        Material(
                          color: Colors.white,
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () => Navigator.of(sheetCtx).pop(),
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
                    if (enderecos.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      ...enderecos.asMap().entries.map((entry) {
                        final idx = entry.key;
                        final end = entry.value;
                        final ativo = end['padrao'] == true ||
                            (!enderecos.any((e) => e['padrao'] == true) &&
                                idx == 0);
                        final rua =
                            (end['rua'] ?? end['logradouro'] ?? '').toString();
                        final numero = (end['numero'] ?? '').toString();
                        final bairro = (end['bairro'] ?? '').toString();
                        final cidade = (end['cidade'] ?? '').toString();
                        final uf = (end['uf'] ?? '').toString();
                        final subtitulo = [
                          if (bairro.isNotEmpty) bairro,
                          if (cidade.isNotEmpty)
                            uf.isNotEmpty ? '$cidade/$uf' : cidade,
                        ].join(' • ');
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: ativo
                                ? Border.all(color: _verde, width: 1.5)
                                : null,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.04),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () {
                                definirEnderecoPadraoAppState(idx);
                                Navigator.of(sheetCtx).pop();
                              },
                              borderRadius: BorderRadius.circular(16),
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Row(
                                  children: [
                                    Icon(
                                      ativo
                                          ? Icons.radio_button_checked_rounded
                                          : Icons.radio_button_off_rounded,
                                      color: ativo ? _verde : _textoSuave,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            numero.isNotEmpty
                                                ? '$rua, $numero'
                                                : rua,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: _texto,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          if (subtitulo.isNotEmpty)
                                            Padding(
                                              padding:
                                                  const EdgeInsets.only(top: 2),
                                              child: Text(
                                                subtitulo,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  color: _textoSuave,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ),
                                          if (ativo)
                                            Padding(
                                              padding:
                                                  const EdgeInsets.only(top: 4),
                                              child: Text(
                                                estado.entregaForaDeArea
                                                    ? 'Fora da área de entrega (${estado.entregaDistanciaTexto} • Máx. 25 km)'
                                                    : '${estado.entregaDistanciaTexto} • ${estado.entregaFaixaTempo} • Taxa ${estado.entregaTaxaBaseFormatada}',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  color: estado.entregaForaDeArea
                                                      ? const Color(0xFFD9381E)
                                                      : _verde,
                                                  fontSize: 11.5,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                    if (ativo)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 9,
                                          vertical: 3.5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: _verde,
                                          borderRadius:
                                              BorderRadius.circular(99),
                                        ),
                                        child: const Text(
                                          'Ativo',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ],
                    if (!mostrarNovoForm)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: OutlinedButton.icon(
                          onPressed: () =>
                              setSheetState(() => mostrarNovoForm = true),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: _verde,
                            side: const BorderSide(color: _verde, width: 1.3),
                            minimumSize: const Size.fromHeight(48),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          icon: const Icon(Icons.add_location_alt_outlined,
                              size: 18),
                          label: const Text(
                            'Adicionar novo endereço rápido',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    if (mostrarNovoForm) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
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
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text(
                              'Novo endereço de entrega',
                              style: TextStyle(
                                color: _texto,
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Digite o CEP para preencher rua, bairro e cidade automaticamente.',
                              style: TextStyle(
                                color: _textoSuave,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: cepCtrl,
                                    keyboardType: TextInputType.number,
                                    style: const TextStyle(
                                      color: _texto,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                      LengthLimitingTextInputFormatter(8),
                                    ],
                                    decoration: dec(
                                      'CEP',
                                      '04013-002',
                                      Icons.pin_drop_outlined,
                                    ),
                                    onChanged: (val) {
                                      final dig =
                                          val.replaceAll(RegExp(r'\D'), '');
                                      if (dig.length > 5) {
                                        final fmt =
                                            '${dig.substring(0, 5)}-${dig.substring(5)}';
                                        if (cepCtrl.text != fmt) {
                                          cepCtrl.value = TextEditingValue(
                                            text: fmt,
                                            selection: TextSelection.collapsed(
                                                offset: fmt.length),
                                          );
                                        }
                                      }
                                      if (dig.length == 8 &&
                                          dig != ultimoCepBuscado) {
                                        consultarViaCep(dig);
                                      } else if (dig.length < 8 &&
                                          mensagemCep != null) {
                                        ultimoCepBuscado = '';
                                        setSheetState(() {
                                          mensagemCep = null;
                                          erroCep = false;
                                        });
                                      }
                                    },
                                  ),
                                ),
                                const SizedBox(width: 8),
                                SizedBox(
                                  height: 46,
                                  child: FilledButton(
                                    onPressed: buscandoCep
                                        ? null
                                        : () {
                                            final dig = cepCtrl.text
                                                .replaceAll(RegExp(r'\D'), '');
                                            if (dig.length == 8) {
                                              consultarViaCep(dig);
                                            } else {
                                              setSheetState(() {
                                                erroCep = true;
                                                mensagemCep =
                                                    'Digite os 8 números do CEP.';
                                              });
                                            }
                                          },
                                    style: FilledButton.styleFrom(
                                      backgroundColor: _verde,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 14),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: buscandoCep
                                        ? const SizedBox(
                                            width: 18,
                                            height: 18,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white,
                                            ),
                                          )
                                        : const Text(
                                            'Buscar',
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                  ),
                                ),
                              ],
                            ),
                            if (mensagemCep != null) ...[
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Icon(
                                    erroCep
                                        ? Icons.info_outline_rounded
                                        : Icons.check_circle_outline_rounded,
                                    size: 15,
                                    color: erroCep
                                        ? const Color(0xFFD9381E)
                                        : const Color(0xFF1F7A3A),
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      mensagemCep!,
                                      style: TextStyle(
                                        color: erroCep
                                            ? const Color(0xFFD9381E)
                                            : const Color(0xFF1F7A3A),
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                            const SizedBox(height: 10),
                            TextField(
                              controller: ruaCtrl,
                              style: const TextStyle(
                                color: _texto,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                              decoration: dec(
                                'Rua / Avenida',
                                'Ex: Rua Cubatão',
                                Icons.signpost_outlined,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  flex: 2,
                                  child: TextField(
                                    controller: numCtrl,
                                    keyboardType: TextInputType.text,
                                    style: const TextStyle(
                                      color: _texto,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    decoration: dec(
                                      'Número',
                                      '726',
                                      Icons.tag,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  flex: 3,
                                  child: TextField(
                                    controller: bairroCtrl,
                                    style: const TextStyle(
                                      color: _texto,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    decoration: dec(
                                      'Bairro',
                                      'Paraíso',
                                      Icons.map_outlined,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            TextField(
                              controller: compCtrl,
                              style: const TextStyle(
                                color: _texto,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                              decoration: dec(
                                'Complemento (opcional)',
                                'Apto 302, Bloco B',
                                Icons.home_work_outlined,
                              ),
                            ),
                            const SizedBox(height: 14),
                            FilledButton(
                              onPressed: () {
                                final rua = ruaCtrl.text.trim();
                                final numero = numCtrl.text.trim();
                                if (rua.isEmpty || numero.isEmpty) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Informe ao menos a rua e o número.',
                                      ),
                                    ),
                                  );
                                  return;
                                }
                                final anteriores = enderecos
                                    .map((e) => {...e, 'padrao': false})
                                    .toList();
                                final cidadeFinal = cidadeViaCep.trim().isNotEmpty
                                    ? cidadeViaCep.trim()
                                    : 'São Paulo';
                                final ufFinal = ufViaCep.trim().isNotEmpty
                                    ? ufViaCep.trim().toUpperCase()
                                    : 'SP';
                                final novoEnd = <String, dynamic>{
                                  'rua': rua,
                                  'logradouro': rua,
                                  'numero': numero,
                                  'bairro': bairroCtrl.text.trim(),
                                  'cidade': cidadeFinal,
                                  'uf': ufFinal,
                                  'cep': cepCtrl.text.trim(),
                                  'complemento': compCtrl.text.trim(),
                                  'referencia': '',
                                  'padrao': true,
                                };
                                estado.update(() {
                                  estado.enderecosSalvos = [
                                    novoEnd,
                                    ...anteriores,
                                  ];
                                });
                                persistirEnderecosAppState();
                                EntregaCalculator.calcularParaEnderecoAtivo(
                                    forcar: true);
                                enviarEnderecoParaServidor(novoEnd);
                                Navigator.of(sheetCtx).pop();
                              },
                              style: FilledButton.styleFrom(
                                backgroundColor: _verde,
                                foregroundColor: Colors.white,
                                minimumSize: const Size.fromHeight(48),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: const Text(
                                'Salvar e usar este endereço',
                                style: TextStyle(fontWeight: FontWeight.w800),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: () {
                        Navigator.of(sheetCtx).pop();
                        context.pushNamed('CadastroEnderecoPage');
                      },
                      icon: const Icon(
                        Icons.edit_location_alt_outlined,
                        size: 18,
                        color: _verde,
                      ),
                      label: const Text(
                        'Gerenciar todos os endereços',
                        style: TextStyle(
                          color: _terracota,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final estado = FFAppState();
    final topInset = MediaQuery.paddingOf(context).top;
    final ctrl = _buscaCtrl;

    return AnimatedBuilder(
      animation: Listenable.merge([estado, ctrl]),
      builder: (context, _) {
        final endAtivo = _enderecoAtivo(estado);
        final textoEnd = _resumoEndereco(endAtivo);
        final totalSacola = _totalItensSacola(estado);
        final primeiroNome = estado.primeiroNomeUsuario;
        final saudacaoTexto = primeiroNome.isNotEmpty
            ? 'Olá $primeiroNome'
            : 'Olá, bem-vindo';

        void abrirDrawerPerfil() {
          if (estado.vibracaoESons) {
            HapticFeedback.lightImpact();
          }
          if (widget.onAbrirMenuPerfil != null) {
            widget.onAbrirMenuPerfil!.call();
          } else {
            Scaffold.maybeOf(context)?.openDrawer();
          }
        }

        return Container(
          width: widget.width ?? double.infinity,
          padding: EdgeInsets.fromLTRB(16, topInset + 8, 16, 14),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [_verde, _verdeEscuro],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Linha superior: avatar com selo de menu (abre Drawer "Minha conta") + saudação & endereço + cupons + sacola
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: abrirDrawerPerfil,
                      child: const SizedBox(
                        width: 46,
                        height: 46,
                        child: Center(
                          child: AvatarPerfilSaborMineiro(
                            tamanho: 44,
                            mostrarSeloDourado: true,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Saudação personalizada + seletor de endereço
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 1,
                          ),
                          child: Text(
                            saudacaoTexto,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 21,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.3,
                              height: 1.15,
                            ),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () {
                              if (estado.vibracaoESons) {
                                HapticFeedback.selectionClick();
                              }
                              _abrirSeletorEnderecoRapido(context);
                            },
                            borderRadius: BorderRadius.circular(10),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 2,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.location_on_rounded,
                                        size: 11.5,
                                        color: _dourado,
                                      ),
                                      const SizedBox(width: 3),
                                      Text(
                                        'Entregar em',
                                        style: TextStyle(
                                          color: Colors.white
                                              .withValues(alpha: 0.78),
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w600,
                                          height: 1.1,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 1),
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          textoEnd,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w700,
                                            height: 1.18,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 2),
                                      const Icon(
                                        Icons.keyboard_arrow_down_rounded,
                                        color: _dourado,
                                        size: 18,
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
                  const SizedBox(width: 6),
                  // Botão de Cupons com indicador discreto
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        context.pushNamed('cupons');
                      },
                      borderRadius: BorderRadius.circular(14),
                      child: SizedBox(
                        width: 44,
                        height: 44,
                        child: Center(
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.13),
                                  borderRadius: BorderRadius.circular(13),
                                  border: Border.all(
                                    color:
                                        Colors.white.withValues(alpha: 0.18),
                                  ),
                                ),
                                child: const Icon(
                                  Icons.local_offer_outlined,
                                  color: Colors.white,
                                  size: 19,
                                ),
                              ),
                              Positioned(
                                right: -2,
                                top: -2,
                                child: Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: _dourado,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: _verde,
                                      width: 1.6,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  // Botão da Sacola com badge contador
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        context.pushNamed('carrinho');
                      },
                      borderRadius: BorderRadius.circular(14),
                      child: SizedBox(
                        width: 44,
                        height: 44,
                        child: Center(
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.13),
                                  borderRadius: BorderRadius.circular(13),
                                  border: Border.all(
                                    color:
                                        Colors.white.withValues(alpha: 0.18),
                                  ),
                                ),
                                child: const Icon(
                                  Icons.shopping_bag_outlined,
                                  color: Colors.white,
                                  size: 19.5,
                                ),
                              ),
                              Positioned(
                                right: -4,
                                top: -4,
                                child: Container(
                                  constraints: const BoxConstraints(
                                    minWidth: 19,
                                    minHeight: 19,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: totalSacola > 0
                                        ? _dourado
                                        : Colors.white.withValues(alpha: 0.25),
                                    borderRadius: BorderRadius.circular(99),
                                    border: Border.all(
                                      color: _verde,
                                      width: 1.6,
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    totalSacola > 99 ? '99+' : '$totalSacola',
                                    style: TextStyle(
                                      color: totalSacola > 0
                                          ? _verde
                                          : Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w900,
                                      height: 1.0,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 11),
              // Linha inferior integrada ao bloco verde: busca arredondada em branco/creme
              Container(
                height: 44,
                decoration: BoxDecoration(
                  color: _cremeSurface,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x22000000),
                      blurRadius: 10,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: TextField(
                  controller: ctrl,
                  textInputAction: TextInputAction.search,
                  onChanged: (_) => widget.onBuscaChanged?.call(),
                  style: const TextStyle(
                    color: _texto,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                  cursorColor: _verde,
                  decoration: InputDecoration(
                    hintText: 'Buscar no Sabor Local...',
                    hintStyle: TextStyle(
                      color: _textoSuave.withValues(alpha: 0.85),
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                    ),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: _verde,
                      size: 20,
                    ),
                    prefixIconConstraints: const BoxConstraints(
                      minWidth: 42,
                      minHeight: 42,
                    ),
                    suffixIcon: ctrl.text.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              ctrl.clear();
                              widget.onBuscaChanged?.call();
                            },
                            icon: const Icon(
                              Icons.close_rounded,
                              color: _textoSuave,
                              size: 18,
                            ),
                          )
                        : null,
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 11,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
