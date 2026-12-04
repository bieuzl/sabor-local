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

import 'dart:math' as math;

/// Barra segmentada animada estilo Keeta / 99Food com 4 etapas:
/// Confirmado -> Preparando -> Em rota -> Entregue.
///
/// - Etapas concluídas: preenchidas 100% fixas em verde.
/// - Etapa atual:
///   * Confirmado / Preparando: preenchimento pulsante + onda shimmer contínua.
///   * Em rota: largura acompanhando [progressoEmRota] (0.0..1.0) com brilho animado na ponta.
/// - Entregue: todas as 4 barras 100% fixas em verde (animação pausada).
class BarraProgressoEntregaKeeta extends StatefulWidget {
  const BarraProgressoEntregaKeeta({
    super.key,
    required this.etapaAtual,
    this.progressoEmRota = 0.0,
    this.sobreFundoEscuro = false,
    this.mostrarRotulos = true,
    this.alturaBarra = 5.0,
  });

  /// 0 = Confirmado, 1 = Preparando, 2 = Em rota, 3 = Entregue
  final int etapaAtual;

  /// Progresso real (0.0 a 1.0) dentro da etapa "Em rota" acompanhando a moto no mapa.
  final double progressoEmRota;

  /// true sobre o card verde escuro (#1B3B1A) do mapa; false sobre o card branco da Home.
  final bool sobreFundoEscuro;

  final bool mostrarRotulos;
  final double alturaBarra;

  @override
  State<BarraProgressoEntregaKeeta> createState() =>
      _BarraProgressoEntregaKeetaState();
}

class _BarraProgressoEntregaKeetaState extends State<BarraProgressoEntregaKeeta>
    with SingleTickerProviderStateMixin {
  static const Color _verdeMarca = Color(0xFF1B3B1A);
  static const Color _verdeVibranteEscuro = Color(0xFF4ADE80);
  static const Color _verdeSucessoClaro = Color(0xFF1F7A3A);
  static const Color _dourado = Color(0xFFE89B25);
  static const Color _textoClaro = Color(0xFF111827);
  static const Color _textoSuaveClaro = Color(0xFF6B7280);

  static const List<String> _etapas = [
    'Confirmado',
    'Preparando',
    'Em rota',
    'Entregue',
  ];

  late final AnimationController _animCtrl;

  bool get _entregue => widget.etapaAtual >= _etapas.length - 1;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1450),
    );
    if (!_entregue) {
      _animCtrl.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant BarraProgressoEntregaKeeta oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_entregue) {
      if (_animCtrl.isAnimating) {
        _animCtrl.stop();
      }
    } else {
      if (!_animCtrl.isAnimating) {
        _animCtrl.repeat();
      }
    }
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  Widget _construirSegmento({
    required int indice,
    required double faseAnim,
  }) {
    final bool tudoConcluido = _entregue;
    final bool concluido = tudoConcluido || indice < widget.etapaAtual;
    final bool ativo = !tudoConcluido && indice == widget.etapaAtual;

    final Color corTrilha = widget.sobreFundoEscuro
        ? Colors.white.withValues(alpha: 0.20)
        : const Color(0xFFE5E7EB);

    final Color corConcluido = widget.sobreFundoEscuro
        ? _verdeVibranteEscuro
        : (tudoConcluido ? _verdeSucessoClaro : _verdeMarca);

    final Color corAtivoBase = widget.sobreFundoEscuro
        ? _verdeVibranteEscuro
        : _verdeMarca;

    final Color corBrilho = widget.sobreFundoEscuro
        ? Colors.white
        : _dourado;

    return Expanded(
      child: Container(
        height: widget.alturaBarra,
        margin: EdgeInsets.only(right: indice == _etapas.length - 1 ? 0 : 6),
        decoration: BoxDecoration(
          color: corTrilha,
          borderRadius: BorderRadius.circular(99),
        ),
        clipBehavior: Clip.antiAlias,
        child: concluido
            ? ColoredBox(color: corConcluido)
            : (ativo
                ? LayoutBuilder(
                    builder: (context, constraints) {
                      final double larguraTotal = constraints.maxWidth;
                      if (larguraTotal <= 0) return const SizedBox.shrink();

                      // Confirmado (0) / Preparando (1): pulso suave + onda shimmer esquerda -> direita
                      if (indice < 2) {
                        final double pulso =
                            0.76 + 0.24 * (0.5 + 0.5 * math.sin(faseAnim * math.pi * 2));
                        final double posShimmer = -0.55 + (faseAnim * 2.10);
                        return Stack(
                          fit: StackFit.expand,
                          children: [
                            ColoredBox(
                              color: corAtivoBase.withValues(alpha: pulso),
                            ),
                            FractionallySizedBox(
                              alignment: Alignment(posShimmer * 2 - 1, 0),
                              widthFactor: 0.52,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      corBrilho.withValues(alpha: 0.0),
                                      corBrilho.withValues(alpha: 0.65),
                                      corBrilho.withValues(alpha: 0.0),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      }

                      // Em rota (2): preenchimento real acompanhando a moto (0%..100%) + brilho na ponta
                      final double fracao =
                          widget.progressoEmRota.clamp(0.08, 1.0);
                      final double larguraPreenchida =
                          (larguraTotal * fracao).clamp(6.0, larguraTotal);
                      final double pulsoPonta =
                          0.55 + 0.45 * (0.5 + 0.5 * math.sin(faseAnim * math.pi * 2));

                      return Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          width: larguraPreenchida,
                          height: widget.alturaBarra,
                          decoration: BoxDecoration(
                            color: corAtivoBase,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              // Onda luminosa deslizando sobre o trecho percorrido
                              FractionallySizedBox(
                                alignment:
                                    Alignment((-0.6 + faseAnim * 2.2) * 2 - 1, 0),
                                widthFactor: 0.45,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        corBrilho.withValues(alpha: 0.0),
                                        corBrilho.withValues(alpha: 0.52),
                                        corBrilho.withValues(alpha: 0.0),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              // Ponta luminosa pulsante acompanhando o progresso da moto
                              Align(
                                alignment: Alignment.centerRight,
                                child: Container(
                                  width: 12,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        corAtivoBase.withValues(alpha: 0.0),
                                        corBrilho.withValues(alpha: pulsoPonta),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  )
                : const SizedBox.shrink()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool tudoConcluido = _entregue;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedBuilder(
          animation: _animCtrl,
          builder: (context, _) {
            return Row(
              children: List.generate(
                _etapas.length,
                (i) => _construirSegmento(
                  indice: i,
                  faseAnim: _animCtrl.value,
                ),
              ),
            );
          },
        ),
        if (widget.mostrarRotulos) ...[
          const SizedBox(height: 6),
          Row(
            children: List.generate(_etapas.length, (i) {
              final bool ativo = !tudoConcluido && i == widget.etapaAtual;
              final bool concluido = tudoConcluido || i < widget.etapaAtual;
              final Color corTexto = widget.sobreFundoEscuro
                  ? (tudoConcluido
                      ? _verdeVibranteEscuro
                      : (ativo
                          ? _verdeVibranteEscuro
                          : (concluido
                              ? Colors.white
                              : Colors.white.withValues(alpha: 0.55))))
                  : (tudoConcluido
                      ? _verdeSucessoClaro
                      : (ativo
                          ? _verdeMarca
                          : (concluido ? _textoClaro : _textoSuaveClaro)));

              return Expanded(
                child: Text(
                  _etapas[i],
                  textAlign: i == 0
                      ? TextAlign.left
                      : (i == _etapas.length - 1
                          ? TextAlign.right
                          : TextAlign.center),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: corTexto,
                    fontSize: 10.5,
                    fontWeight: (tudoConcluido || ativo)
                        ? FontWeight.w800
                        : FontWeight.w500,
                  ),
                ),
              );
            }),
          ),
        ],
      ],
    );
  }
}
