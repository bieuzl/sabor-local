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

import 'dart:ui';
import 'package:flutter/services.dart';

class BarraNavegacaoBolhaSaborLocal extends StatefulWidget {
  const BarraNavegacaoBolhaSaborLocal({
    super.key,
    this.width,
    this.height,
    this.abaAtiva,
  });

  final double? width;
  final double? height;
  final String? abaAtiva;

  @override
  State<BarraNavegacaoBolhaSaborLocal> createState() =>
      _BarraNavegacaoBolhaSaborLocalState();
}

class _BarraNavegacaoBolhaSaborLocalState
    extends State<BarraNavegacaoBolhaSaborLocal> {
  static const Color _verde = Color(0xFF1B3B1A);
  static const Color _vidroFundo = Color(0xC8FFFFFF);
  static const Color _bordaVidro = Color(0xA6FFFFFF);
  static const Color _inativo = Color(0xFF6B7280);

  String get _ativa => (widget.abaAtiva ?? 'inicio').trim().toLowerCase();

  void _navegar(String id, String rota) {
    if (id == _ativa) return;
    if (FFAppState().vibracaoESons) {
      HapticFeedback.selectionClick();
    }
    context.goNamed(rota);
  }

  Widget _aba({
    required String id,
    required String label,
    required IconData iconeAtivo,
    required IconData iconeInativo,
    required String rota,
  }) {
    final selecionado = _ativa == id;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _navegar(id, rota),
        child: SizedBox(
          height: 58,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedScale(
                scale: selecionado ? 1.06 : 1.0,
                duration: const Duration(milliseconds: 180),
                curve: const Cubic(0.23, 1, 0.32, 1),
                child: Icon(
                  selecionado ? iconeAtivo : iconeInativo,
                  color: selecionado ? _verde : _inativo,
                  size: 22,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: selecionado ? _verde : _inativo,
                  fontSize: 11,
                  fontWeight: selecionado ? FontWeight.w800 : FontWeight.w500,
                  height: 1.05,
                  letterSpacing: -0.1,
                ),
              ),
              const SizedBox(height: 3),
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: const Cubic(0.23, 1, 0.32, 1),
                width: selecionado ? 16 : 0,
                height: 2.5,
                decoration: BoxDecoration(
                  color: _verde,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SafeArea(
        top: false,
        left: false,
        right: false,
        minimum: const EdgeInsets.only(bottom: 10),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
          child: Align(
            alignment: Alignment.bottomCenter,
            heightFactor: 1.0,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 340),
              child: Container(
                height: 58,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(29),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 20,
                      offset: const Offset(0, 6),
                    ),
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(29),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: _vidroFundo,
                        borderRadius: BorderRadius.circular(29),
                        border: Border.all(
                          color: _bordaVidro,
                          width: 1.2,
                        ),
                      ),
                      child: Row(
                        children: [
                          _aba(
                            id: 'inicio',
                            label: 'Início',
                            iconeAtivo: Icons.home_rounded,
                            iconeInativo: Icons.home_outlined,
                            rota: 'HomePage',
                          ),
                          _aba(
                            id: 'cardapio',
                            label: 'Cardápio',
                            iconeAtivo: Icons.restaurant_menu_rounded,
                            iconeInativo: Icons.restaurant_menu_outlined,
                            rota: 'cardapio',
                          ),
                          _aba(
                            id: 'pedidos',
                            label: 'Pedidos',
                            iconeAtivo: Icons.receipt_long_rounded,
                            iconeInativo: Icons.receipt_long_outlined,
                            rota: 'MeusPedidos',
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
