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

import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';

class ConfirmacaoPagamentoSaborLocal extends StatefulWidget {
  const ConfirmacaoPagamentoSaborLocal({
    super.key,
    this.width,
    this.height,
    this.metodoPagamento,
    this.numeroPedido,
    this.restauranteLatLng,
    this.clienteLatLng,
    this.pedidoCriadoEm,
    this.tempoEstimadoMinutos,
  });

  final double? width;
  final double? height;
  final String? metodoPagamento;
  final String? numeroPedido;
  final LatLng? restauranteLatLng;
  final LatLng? clienteLatLng;
  final DateTime? pedidoCriadoEm;
  final int? tempoEstimadoMinutos;

  @override
  State<ConfirmacaoPagamentoSaborLocal> createState() =>
      _ConfirmacaoPagamentoSaborLocalState();
}

class _ConfirmacaoPagamentoSaborLocalState
    extends State<ConfirmacaoPagamentoSaborLocal> {
  static const Color _fundo = Color(0xFFF6F7F9);
  static const Color _verde = Color(0xFF1B3B1A);
  static const Color _verdeSucesso = Color(0xFF1F7A3A);
  static const Color _dourado = Color(0xFFE89B25);
  static const Color _borda = Color(0xFFECEEF2);
  static const Color _texto = Color(0xFF111827);
  static const Color _textoSuave = Color(0xFF6B7280);

  bool _navegou = false;
  bool _codigoCopiado = false;

  @override
  void initState() {
    super.initState();
    _garantirPedidoAtivoSalvo();
  }

  String _numeroResolvido(FFAppState estado) {
    final param = (widget.numeroPedido ?? '').trim();
    if (param.isNotEmpty) {
      return param.startsWith('#') ? param : '#$param';
    }
    final ativos = estado.pedidosAtivos;
    if (ativos.isNotEmpty) {
      final idAtivo = (ativos.first['id'] ?? ativos.first['pedidoId'] ?? '')
          .toString()
          .trim();
      if (idAtivo.isNotEmpty) {
        return idAtivo.startsWith('#') ? idAtivo : '#$idAtivo';
      }
    }
    return '';
  }

  Map<String, dynamic>? _pedidoRealCorrespondente(
    FFAppState estado,
    String numero,
  ) {
    final norm = FFAppState.normalizarNumeroPedido(numero);
    if (norm.isEmpty) return null;

    final ativo = estado.buscarPedidoAtivoPorId(norm);
    Map<String, dynamic>? historico;
    for (final raw in estado.pedidosUsuario.whereType<Map>()) {
      final n =
          FFAppState.normalizarNumeroPedido((raw['numero'] ?? raw['id'])?.toString());
      if (n == norm) {
        historico = Map<String, dynamic>.from(raw);
        break;
      }
    }

    if (ativo != null && historico != null) {
      return {
        ...historico,
        ...ativo,
      };
    }
    return ativo ?? historico;
  }

  void _garantirPedidoAtivoSalvo() {
    final estado = FFAppState();
    final numero = _numeroResolvido(estado);
    if (numero.isEmpty) return;

    if (estado.buscarPedidoAtivoPorId(numero) != null) return;

    final pedido = _pedidoRealCorrespondente(estado, numero);
    if (pedido == null) return;

    final criadoEm = widget.pedidoCriadoEm ??
        DateTime.fromMillisecondsSinceEpoch(
          FFAppState.parseDataHoraPedidoMs(pedido['created_at']) > 0
              ? FFAppState.parseDataHoraPedidoMs(pedido['created_at'])
              : DateTime.now().millisecondsSinceEpoch,
        );
    final totalNum = num.tryParse(
      (pedido['valorTotal'] ?? pedido['total'] ?? '').toString(),
    );
    final codSalvo =
        (pedido['codigoEntrega'] ?? pedido['codigo_entrega'] ?? '')
            .toString()
            .trim();
    final codigoEntrega = codSalvo.length == 4
        ? codSalvo
        : estado.gerarCodigoEntregaDoUsuario();
    final durBase = estado.entregaDuracaoTrajetoBaseSegundos;
    final durTrans = estado.entregaDuracaoTrajetoTransitoSegundos;
    final qtdItens = (pedido['qtd_itens'] is num && (pedido['qtd_itens'] as num) > 0)
        ? (pedido['qtd_itens'] as num).toInt()
        : 1;
    final prepSeg = (6 + (qtdItens > 1 ? (qtdItens - 1) * 2 : 0)) * 60;
    final durTotalSeg = 20 + prepSeg + durTrans;

    estado.adicionarPedidoAtivo({
      'id': numero,
      'pedidoId': numero,
      'status': 'Confirmado',
      'codigoEntrega': codigoEntrega,
      'distanciaKm': estado.entregaDistanciaKm,
      'qtdItens': qtdItens,
      'confirmacaoSegundos': 20,
      'preparoSegundos': prepSeg,
      'duracaoBaseTrajetoSegundos': durBase,
      'duracaoTransitoTrajetoSegundos': durTrans,
      'duracaoSegundos': durTotalSeg,
      'transitoIntenso': estado.entregaTransitoIntenso,
      'horarioPrevisto': dateTimeFormat(
        'HH:mm',
        criadoEm.add(Duration(seconds: durTotalSeg)),
      ),
      'itensResumo':
          (pedido['resumo_itens'] ?? pedido['itensResumo'] ?? '').toString(),
      'enderecoEntrega':
          (pedido['endereco'] ?? pedido['enderecoEntrega'] ?? '').toString(),
      'metodoPagamento':
          (widget.metodoPagamento ?? pedido['forma_pagamento'] ?? '').toString(),
      'timestamp': criadoEm.millisecondsSinceEpoch,
      'timestampInicio': criadoEm.millisecondsSinceEpoch,
      'tempoEstimadoMinutos': (durTotalSeg / 60).ceil(),
      if (totalNum != null) 'valorTotal': totalNum.toDouble(),
      if (totalNum != null) 'total': totalNum.toDouble(),
      'dataHora': dateTimeFormat('dd/MM/yyyy HH:mm', criadoEm),
      'progressoRota': 0.0,
    });
  }

  void _irParaRastreio(
    BuildContext context,
    FFAppState estado,
    String numero,
    Map<String, dynamic>? pedido,
  ) {
    if (!mounted || _navegou) return;
    _navegou = true;
    HapticFeedback.mediumImpact();
    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    final tsMs = FFAppState.parseDataHoraPedidoMs(
      pedido?['timestamp'] ?? pedido?['timestampInicio'] ?? pedido?['created_at'],
    );
    final criadoEm = widget.pedidoCriadoEm ??
        (tsMs > 0 ? DateTime.fromMillisecondsSinceEpoch(tsMs) : DateTime.now());
    final tempoEst = (pedido?['tempoEstimadoMinutos'] is num)
        ? (pedido!['tempoEstimadoMinutos'] as num).toInt()
        : (widget.tempoEstimadoMinutos ?? estado.entregaTempoMinutos);
    final totalNum = num.tryParse(
      (pedido?['valorTotal'] ?? pedido?['total'] ?? '').toString(),
    );
    final resumo =
        (pedido?['itensResumo'] ?? pedido?['resumo_itens'] ?? '').toString();
    final latSalva = pedido?['clienteLat'] ?? pedido?['cliente_lat'];
    final lngSalva = pedido?['clienteLng'] ?? pedido?['cliente_lng'];
    final destinoLatLng = widget.clienteLatLng ??
        LatLng(
          (latSalva is num && latSalva != 0)
              ? latSalva.toDouble()
              : (estado.entregaDestinoLat ?? -23.5614),
          (lngSalva is num && lngSalva != 0)
              ? lngSalva.toDouble()
              : (estado.entregaDestinoLng ?? -46.6559),
        );

    context.goNamed('HomePage');
    context.pushNamed(
      'RastreioPedido',
      queryParameters: {
        'restauranteLatLng': serializeParam(
          widget.restauranteLatLng ?? LatLng(-23.5756, -46.6423),
          ParamType.LatLng,
        ),
        'clienteLatLng': serializeParam(
          destinoLatLng,
          ParamType.LatLng,
        ),
        'pedidoCriadoEm': serializeParam(
          criadoEm,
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
          'Confirmado',
          ParamType.String,
        ),
        'isEntregue': serializeParam(
          false,
          ParamType.bool,
        ),
        'isPedidoAtivo': serializeParam(
          true,
          ParamType.bool,
        ),
        'dataHora': serializeParam(
          dateTimeFormat('dd/MM/yyyy HH:mm', criadoEm),
          ParamType.String,
        ),
        if (totalNum != null && totalNum > 0)
          'valorTotal': serializeParam(
            totalNum.toDouble(),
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

  void _voltarInicio(BuildContext context) {
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    context.goNamed('HomePage');
  }

  void _copiarCodigo(BuildContext context, String codigo) {
    if (codigo.isEmpty) return;
    Clipboard.setData(ClipboardData(text: codigo));
    HapticFeedback.lightImpact();
    setState(() => _codigoCopiado = true);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: _verde,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          content: Text(
            'Código de entrega $codigo copiado!',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      );
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _codigoCopiado = false);
    });
  }

  String _formatarValor(double? valor) {
    if (valor == null || valor <= 0) return '';
    return 'R\$ ${valor.toStringAsFixed(2).replaceAll('.', ',')}';
  }

  IconData _iconePagamento(String metodo) {
    final m = metodo.toLowerCase();
    if (m.contains('pix')) return Icons.pix_rounded;
    if (m.contains('dinheiro')) return Icons.payments_outlined;
    if (m.contains('entrega') || m.contains('maquininha')) {
      return Icons.point_of_sale_rounded;
    }
    return Icons.credit_card_rounded;
  }

  Widget _linhaRecibo({
    required IconData icone,
    required String rotulo,
    required String valor,
    bool destaque = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: _verde.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icone, size: 17, color: _verde),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                rotulo,
                style: const TextStyle(
                  color: _textoSuave,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                valor,
                style: TextStyle(
                  color: destaque ? _verde : _texto,
                  fontSize: destaque ? 14.5 : 13.5,
                  fontWeight: destaque ? FontWeight.w800 : FontWeight.w700,
                  height: 1.25,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final estado = FFAppState();
    return AnimatedBuilder(
      animation: estado,
      builder: (context, _) {
        final numero = _numeroResolvido(estado);
        final pedido = _pedidoRealCorrespondente(estado, numero);
        final crono = numero.isNotEmpty
            ? estado.calcularCronometroParaPedido(numero)
            : null;

        final metodoReal = ((widget.metodoPagamento ?? '').trim().isNotEmpty
                ? widget.metodoPagamento!.trim()
                : (pedido?['metodoPagamento'] ?? pedido?['forma_pagamento'] ?? '')
                    .toString()
                    .trim());
        final ehPix = metodoReal.toLowerCase().contains('pix');
        final ehEntrega = metodoReal.toLowerCase().contains('entrega') ||
            metodoReal.toLowerCase().contains('dinheiro');

        final subtitulo = ehPix
            ? 'Pix recebido na hora! A cozinha do Sabor Local já iniciou o preparo.'
            : (ehEntrega
                ? 'Recebemos seu pedido! O pagamento será feito na entrega.'
                : 'Pagamento aprovado! A cozinha do Sabor Local já iniciou o preparo.');

        final codigoEntrega = (crono != null && crono.codigoEntrega.length == 4)
            ? crono.codigoEntrega
            : (pedido?['codigoEntrega'] ?? pedido?['codigo_entrega'] ?? '')
                .toString()
                .trim();

        final valorTotal = double.tryParse(
          (pedido?['valorTotal'] ?? pedido?['total'] ?? '').toString(),
        );
        final valorFmt = _formatarValor(valorTotal);

        final enderecoReal =
            (pedido?['enderecoEntrega'] ?? pedido?['endereco'] ?? '')
                .toString()
                .trim();

        final String previsaoTexto;
        if (crono != null) {
          previsaoTexto =
              '${crono.previsaoHoraTexto} (aprox. ${crono.minutosRestantes} min)';
        } else {
          final tsMs = FFAppState.parseDataHoraPedidoMs(
            pedido?['timestamp'] ?? pedido?['created_at'],
          );
          final baseDt = widget.pedidoCriadoEm ??
              (tsMs > 0
                  ? DateTime.fromMillisecondsSinceEpoch(tsMs)
                  : DateTime.now());
          final minEst = widget.tempoEstimadoMinutos ??
              ((pedido?['tempoEstimadoMinutos'] is num)
                  ? (pedido!['tempoEstimadoMinutos'] as num).toInt()
                  : estado.entregaTempoMinutos);
          final prevDt = baseDt.add(Duration(minutes: minEst));
          previsaoTexto =
              '${dateTimeFormat('HH:mm', prevDt)} (aprox. $minEst min)';
        }

        final codigoEspacado = codigoEntrega.length == 4
            ? codigoEntrega.split('').join(' ')
            : codigoEntrega;

        return Container(
          width: widget.width ?? double.infinity,
          height: widget.height ?? double.infinity,
          color: _fundo,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
                  padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 440),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Selo moderno de sucesso em verde #1B3B1A com animação suave
                          Center(
                            child: SizedBox(
                              width: 112,
                              height: 112,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Container(
                                    width: 108,
                                    height: 108,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: _verde.withValues(alpha: 0.07),
                                    ),
                                  )
                                      .animate(
                                        onPlay: (c) => c.repeat(reverse: true),
                                      )
                                      .scale(
                                        begin: const Offset(0.92, 0.92),
                                        end: const Offset(1.06, 1.06),
                                        duration: 1100.ms,
                                        curve: Curves.easeInOut,
                                      ),
                                  Container(
                                    width: 84,
                                    height: 84,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: _verde.withValues(alpha: 0.13),
                                    ),
                                  )
                                      .animate()
                                      .scale(
                                        begin: const Offset(0.5, 0.5),
                                        end: const Offset(1.0, 1.0),
                                        duration: 420.ms,
                                        curve: Curves.easeOutBack,
                                      )
                                      .fadeIn(duration: 280.ms),
                                  Container(
                                    width: 64,
                                    height: 64,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: _verde,
                                      boxShadow: [
                                        BoxShadow(
                                          color: _verde.withValues(alpha: 0.28),
                                          blurRadius: 16,
                                          offset: const Offset(0, 6),
                                        ),
                                      ],
                                    ),
                                    child: const Icon(
                                      Icons.check_rounded,
                                      color: Colors.white,
                                      size: 36,
                                    ),
                                  )
                                      .animate()
                                      .scale(
                                        begin: const Offset(0.0, 0.0),
                                        end: const Offset(1.0, 1.0),
                                        delay: 90.ms,
                                        duration: 500.ms,
                                        curve: Curves.elasticOut,
                                      ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Pedido confirmado!',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: _texto,
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.4,
                              height: 1.15,
                            ),
                          )
                              .animate()
                              .fadeIn(delay: 140.ms, duration: 300.ms)
                              .slideY(
                                begin: 0.14,
                                end: 0,
                                curve: Curves.easeOutCubic,
                              ),
                          const SizedBox(height: 6),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Text(
                              subtitulo,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: _textoSuave,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w500,
                                height: 1.4,
                              ),
                            ),
                          ).animate().fadeIn(delay: 200.ms, duration: 300.ms),
                          const SizedBox(height: 22),

                          // Card de recibo moderno em branco puro (#FFFFFF)
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(22),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.05),
                                  blurRadius: 20,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // Cabeçalho do recibo: número real do pedido + valor
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'NÚMERO DO PEDIDO',
                                          style: TextStyle(
                                            color: _textoSuave,
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 0.6,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          numero.isNotEmpty
                                              ? numero
                                              : 'Confirmado',
                                          style: const TextStyle(
                                            color: _texto,
                                            fontSize: 19,
                                            fontWeight: FontWeight.w900,
                                            letterSpacing: -0.2,
                                            fontFeatures: [
                                              FontFeature.tabularFigures(),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (valorFmt.isNotEmpty)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: _fundo,
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: Text(
                                          valorFmt,
                                          style: const TextStyle(
                                            color: _verde,
                                            fontSize: 15,
                                            fontWeight: FontWeight.w900,
                                            fontFeatures: [
                                              FontFeature.tabularFigures(),
                                            ],
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 16),
                                  child: Divider(height: 1, color: _borda),
                                ),
                                if (metodoReal.isNotEmpty) ...[
                                  _linhaRecibo(
                                    icone: _iconePagamento(metodoReal),
                                    rotulo: 'Forma de pagamento',
                                    valor: metodoReal,
                                  ),
                                  const SizedBox(height: 14),
                                ],
                                _linhaRecibo(
                                  icone: Icons.schedule_rounded,
                                  rotulo: 'Previsão de entrega',
                                  valor: previsaoTexto,
                                  destaque: true,
                                ),
                                if (enderecoReal.isNotEmpty) ...[
                                  const SizedBox(height: 14),
                                  _linhaRecibo(
                                    icone: Icons.location_on_outlined,
                                    rotulo: 'Endereço de entrega',
                                    valor: enderecoReal,
                                  ),
                                ],

                                // Bloco destacado com o Código de Entrega de 4 dígitos
                                if (codigoEntrega.length == 4) ...[
                                  const SizedBox(height: 18),
                                  Container(
                                    padding: const EdgeInsets.fromLTRB(
                                      14,
                                      14,
                                      12,
                                      14,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF2F7F2),
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: _verde.withValues(alpha: 0.16),
                                        width: 1,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 40,
                                          height: 40,
                                          decoration: BoxDecoration(
                                            color: _verde,
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          child: const Icon(
                                            Icons.verified_user_rounded,
                                            color: _dourado,
                                            size: 21,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              const Text(
                                                'Código de entrega',
                                                style: TextStyle(
                                                  color: _textoSuave,
                                                  fontSize: 11.5,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                codigoEspacado,
                                                style: const TextStyle(
                                                  color: _verde,
                                                  fontSize: 22,
                                                  fontWeight: FontWeight.w900,
                                                  letterSpacing: 1.8,
                                                  height: 1.1,
                                                  fontFeatures: [
                                                    FontFeature.tabularFigures(),
                                                  ],
                                                ),
                                              ),
                                              const SizedBox(height: 3),
                                              const Text(
                                                'Informe este código ao motoboy na entrega',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  color: _textoSuave,
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        TextButton.icon(
                                          onPressed: () => _copiarCodigo(
                                            context,
                                            codigoEntrega,
                                          ),
                                          style: TextButton.styleFrom(
                                            backgroundColor: Colors.white,
                                            foregroundColor: _codigoCopiado
                                                ? _verdeSucesso
                                                : _verde,
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 11,
                                              vertical: 8,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                          ),
                                          icon: Icon(
                                            _codigoCopiado
                                                ? Icons.check_rounded
                                                : Icons.copy_rounded,
                                            size: 15,
                                          ),
                                          label: Text(
                                            _codigoCopiado
                                                ? 'Copiado'
                                                : 'Copiar',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          )
                              .animate()
                              .fadeIn(delay: 240.ms, duration: 340.ms)
                              .slideY(
                                begin: 0.08,
                                end: 0,
                                curve: Curves.easeOutCubic,
                              ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Rodapé fixo limpo com botão principal sólido #1B3B1A e link secundário
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 16,
                      offset: const Offset(0, -4),
                    ),
                  ],
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(
                          height: 52,
                          child: FilledButton.icon(
                            onPressed: () => _irParaRastreio(
                              context,
                              estado,
                              numero,
                              pedido,
                            ),
                            style: FilledButton.styleFrom(
                              backgroundColor: _verde,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            icon: const Icon(
                              Icons.map_outlined,
                              size: 20,
                            ),
                            label: const Text(
                              'Acompanhar entrega no mapa',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        SizedBox(
                          height: 40,
                          child: TextButton(
                            onPressed: () => _voltarInicio(context),
                            style: TextButton.styleFrom(
                              foregroundColor: _textoSuave,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'Voltar ao início',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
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
        );
      },
    );
  }
}
