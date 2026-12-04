import '/flutter_flow/ff_builtin_enums.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/custom_code/actions/index.dart' as actions;
import '/index.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'cupons_model.dart';
export 'cupons_model.dart';

class CuponsWidget extends StatefulWidget {
  const CuponsWidget({super.key});

  static String routeName = 'cupons';
  static String routePath = '/cupons';

  @override
  State<CuponsWidget> createState() => _CuponsWidgetState();
}

class _CuponsWidgetState extends State<CuponsWidget> with RouteAware {
  late CuponsModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _cupomManualCtrl = TextEditingController();

  static const Color _verde = Color(0xFF1B3B1A);
  static const Color _verdeSucesso = Color(0xFF1F7A3A);
  static const Color _dourado = Color(0xFFE89B25);
  static const Color _erro = Color(0xFFD9381E);
  static const Color _fundo = Color(0xFFF6F7F9);
  static const Color _borda = Color(0xFFECEEF2);
  static const Color _texto = Color(0xFF111827);
  static const Color _textoSuave = Color(0xFF6B7280);

  static const List<Map<String, dynamic>> _catalogo = [
    {
      'codigo': 'BEMVINDO50',
      'pct': 50.0,
      'titulo': 'Na sua primeira compra',
      'regra': 'Sem valor mínimo • Válido em todo o cardápio',
      'destaque': true,
      'tag': 'PRIMEIRA COMPRA',
    },
    {
      'codigo': 'FAMILIA25',
      'pct': 25.0,
      'titulo': 'Em combos especiais',
      'regra': 'Ideal para almoço em família no Sabor Local',
      'destaque': false,
      'tag': 'COMBOS',
    },
    {
      'codigo': 'CAPITAL20',
      'pct': 20.0,
      'titulo': 'Pedidos acima de R\$ 35,00',
      'regra': 'Válido para pratos principais e bebidas',
      'destaque': false,
      'tag': 'ECONOMIA',
    },
    {
      'codigo': 'MINEIRO10',
      'pct': 10.0,
      'titulo': 'Pedidos acima de R\$ 30,00',
      'regra': 'Clássicos artesanais de Minas',
      'destaque': false,
      'tag': 'CLÁSSICOS',
    },
    {
      'codigo': 'SABOR5',
      'pct': 5.0,
      'titulo': 'Pedidos acima de R\$ 20,00',
      'regra': 'Desconto para qualquer pedido do dia',
      'destaque': false,
      'tag': 'DIA A DIA',
    },
  ];

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => CuponsModel());
  }

  @override
  void dispose() {
    _cupomManualCtrl.dispose();
    routeObserver.unsubscribe(this);
    _model.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(CuponsWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    _model.widget = widget;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = DebugModalRoute.of(context);
    if (route != null) {
      routeObserver.subscribe(this, route);
    }
    debugLogGlobalProperty(context);
  }

  @override
  void didPopNext() {
    if (mounted && DebugFlutterFlowModelContext.maybeOf(context) == null) {
      setState(() => _model.isRouteVisible = true);
      debugLogWidgetClass(_model);
    }
  }

  @override
  void didPush() {
    if (mounted && DebugFlutterFlowModelContext.maybeOf(context) == null) {
      setState(() => _model.isRouteVisible = true);
      debugLogWidgetClass(_model);
    }
  }

  @override
  void didPop() {
    _model.isRouteVisible = false;
  }

  @override
  void didPushNext() {
    _model.isRouteVisible = false;
  }

  Future<void> _usarCupom(String codigo, double pct) async {
    await actions.aplicarCupomAppState(context, codigo, pct);
    if (!mounted) return;
    final estado = FFAppState();
    if (estado.cupomCodigo.toUpperCase() != codigo.toUpperCase()) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: _verde,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          content: Text(
            estado.carrinhoItens.isNotEmpty
                ? 'Cupom $codigo aplicado na sua sacola!'
                : 'Cupom $codigo ativado! Escolha seus pratos.',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      );
    if (Navigator.of(context).canPop()) {
      context.pop();
    } else {
      context.goNamed(HomePageWidget.routeName);
    }
  }

  Future<void> _aplicarManual() async {
    final digitado = _cupomManualCtrl.text.trim().toUpperCase();
    if (digitado.isEmpty) return;
    final estado = FFAppState();
    if (digitado == 'BEMVINDO50' && estado.jaFezPrimeiraCompra) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: _erro,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            content: const Text(
              'Cupom válido apenas para a primeira compra',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        );
      return;
    }
    final encontrado = _catalogo.where((c) => c['codigo'] == digitado).toList();
    if (encontrado.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: _erro,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            content: Text(
              'Cupom "$digitado" inválido ou expirado.',
              style: const TextStyle(color: Colors.white),
            ),
          ),
        );
      return;
    }
    _cupomManualCtrl.clear();
    await _usarCupom(
      encontrado.first['codigo'] as String,
      encontrado.first['pct'] as double,
    );
  }

  Widget _construirTicketCupom({
    required Map<String, dynamic> c,
    required bool jaUsado,
    required bool aplicado,
  }) {
    final cod = c['codigo'] as String;
    final pct = (c['pct'] as double).toInt();
    final destaque = c['destaque'] == true;
    final titulo = c['titulo'] as String;
    final regra = c['regra'] as String;
    final tag = c['tag'] as String;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: aplicado
            ? Border.all(color: _verdeSucesso, width: 1.5)
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Canhoto lateral verde Sabor Mineiro (estilo ingresso/voucher)
                  Container(
                    width: 86,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      color: jaUsado
                          ? const Color(0xFF9CA3AF)
                          : (aplicado ? _verdeSucesso : _verde),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '$pct%',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            height: 1.0,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            'OFF',
                            style: TextStyle(
                              color: destaque ? _dourado : Colors.white,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.0,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Linha pontilhada vertical de destaque do ticket
                  SizedBox(
                    width: 1,
                    child: CustomPaint(
                      painter: _TicketDashPainter(
                        color: const Color(0xFFDDE1E7),
                      ),
                    ),
                  ),

                  // Conteúdo limpo do cupom
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF6F7F9),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  cod,
                                  style: const TextStyle(
                                    color: _verde,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.6,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  tag,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: destaque ? _dourado : _textoSuave,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            titulo,
                            style: const TextStyle(
                              color: _texto,
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            regra,
                            style: const TextStyle(
                              color: _textoSuave,
                              fontSize: 12,
                              height: 1.3,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              SizedBox(
                                height: 36,
                                child: FilledButton(
                                  onPressed: jaUsado
                                      ? null
                                      : () {
                                          HapticFeedback.lightImpact();
                                          _usarCupom(cod, c['pct'] as double);
                                        },
                                  style: FilledButton.styleFrom(
                                    backgroundColor:
                                        aplicado ? _verdeSucesso : _verde,
                                    foregroundColor: Colors.white,
                                    disabledBackgroundColor:
                                        const Color(0xFFE5E7EB),
                                    disabledForegroundColor: _textoSuave,
                                    minimumSize: const Size(0, 36),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 18,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  child: Text(
                                    jaUsado
                                        ? 'Usado'
                                        : (aplicado ? 'Ativo ✓' : 'Usar'),
                                    style: const TextStyle(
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
                  ),
                ],
              ),
            ),
            // Recortes semicirculares de ingresso (topo e base)
            Positioned(
              left: 79,
              top: -7,
              child: Container(
                width: 14,
                height: 14,
                decoration: const BoxDecoration(
                  color: _fundo,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Positioned(
              left: 79,
              bottom: -7,
              child: Container(
                width: 14,
                height: 14,
                decoration: const BoxDecoration(
                  color: _fundo,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    DebugFlutterFlowModelContext.maybeOf(context)
        ?.parentModelCallback
        ?.call(_model);

    final estado = FFAppState();

    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: _fundo,
        body: SafeArea(
          top: true,
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Cabeçalho limpo em branco puro
              Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    bottom: BorderSide(color: _borda, width: 1.0),
                  ),
                ),
                padding: const EdgeInsetsDirectional.fromSTEB(
                    10.0, 10.0, 16.0, 12.0),
                child: Row(
                  children: [
                    FlutterFlowIconButton(
                      borderRadius: 12.0,
                      buttonSize: 42.0,
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        color: _texto,
                        size: 22.0,
                      ),
                      onPressed: () async {
                        if (Navigator.of(context).canPop()) {
                          context.pop();
                        } else {
                          context.goNamed(HomePageWidget.routeName);
                        }
                      },
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Meus Cupons',
                            style: FlutterFlowTheme.of(context)
                                .titleLarge
                                .override(
                                  font: GoogleFonts.inter(
                                    fontWeight: FontWeight.w800,
                                  ),
                                  color: _texto,
                                  fontSize: 20,
                                  letterSpacing: -0.2,
                                ),
                          ),
                          const SizedBox(height: 1),
                          const Text(
                            'Aplique um voucher para economizar no pedido',
                            style: TextStyle(
                              color: _textoSuave,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: AnimatedBuilder(
                  animation: estado,
                  builder: (context, _) {
                    final usados = estado.cuponsUtilizados
                        .map((e) => e.trim().toUpperCase())
                        .toSet();
                    final ativoCod = estado.cupomCodigo.trim().toUpperCase();
                    final jaComprou = estado.jaFezPrimeiraCompra;
                    final catalogoVisivel = _catalogo
                        .where((c) =>
                            !(jaComprou &&
                                (c['codigo'] as String).toUpperCase() ==
                                    'BEMVINDO50'))
                        .toList();

                    return SingleChildScrollView(
                      physics: const BouncingScrollPhysics(
                        parent: AlwaysScrollableScrollPhysics(),
                      ),
                      padding: EdgeInsets.fromLTRB(
                        16,
                        16,
                        16,
                        MediaQuery.paddingOf(context).bottom + 28,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Campo superior limpo de código promocional
                          Container(
                            padding: const EdgeInsets.all(14),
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
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Tem um código promocional?',
                                  style: TextStyle(
                                    color: _texto,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    Expanded(
                                      child: TextField(
                                        controller: _cupomManualCtrl,
                                        textCapitalization:
                                            TextCapitalization.characters,
                                        textInputAction: TextInputAction.done,
                                        onSubmitted: (_) => _aplicarManual(),
                                        style: const TextStyle(
                                          color: _texto,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 0.4,
                                        ),
                                        decoration: InputDecoration(
                                          hintText: jaComprou
                                              ? 'Ex: FAMILIA25'
                                              : 'Ex: BEMVINDO50',
                                          hintStyle: const TextStyle(
                                            color: Color(0xFF9CA3AF),
                                            fontWeight: FontWeight.w500,
                                            fontSize: 13.5,
                                          ),
                                          prefixIcon: const Icon(
                                            Icons.confirmation_number_outlined,
                                            color: _verde,
                                            size: 19,
                                          ),
                                          filled: true,
                                          fillColor: _fundo,
                                          isDense: true,
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 13,
                                          ),
                                          enabledBorder: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            borderSide: const BorderSide(
                                              color: _borda,
                                            ),
                                          ),
                                          focusedBorder: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            borderSide: const BorderSide(
                                              color: _verde,
                                              width: 1.5,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    SizedBox(
                                      height: 46,
                                      child: FilledButton(
                                        onPressed: _aplicarManual,
                                        style: FilledButton.styleFrom(
                                          backgroundColor: _verde,
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 18,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                        ),
                                        child: const Text(
                                          'Aplicar',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 13.5,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),
                          Padding(
                            padding: const EdgeInsets.only(left: 2, bottom: 10),
                            child: Text(
                              'Disponíveis para você (${catalogoVisivel.length})',
                              style: const TextStyle(
                                color: _texto,
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          ...catalogoVisivel.map((c) {
                            final cod = c['codigo'] as String;
                            final jaUsado = usados.contains(cod);
                            final aplicado = ativoCod == cod && !jaUsado;
                            return _construirTicketCupom(
                              c: c,
                              jaUsado: jaUsado,
                              aplicado: aplicado,
                            );
                          }),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TicketDashPainter extends CustomPainter {
  const _TicketDashPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;
    const double dashHeight = 5;
    const double dashSpace = 4;
    double startY = 10;
    final endY = size.height - 10;
    while (startY < endY) {
      final nextY = (startY + dashHeight).clamp(0.0, endY);
      canvas.drawLine(
        Offset(size.width / 2, startY),
        Offset(size.width / 2, nextY),
        paint,
      );
      startY += dashHeight + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant _TicketDashPainter oldDelegate) =>
      oldDelegate.color != color;
}
