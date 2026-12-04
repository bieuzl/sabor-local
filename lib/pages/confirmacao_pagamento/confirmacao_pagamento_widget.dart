import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/custom_code/widgets/index.dart' as custom_widgets;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'confirmacao_pagamento_model.dart';
export 'confirmacao_pagamento_model.dart';

/// DSL page ConfirmacaoPagamento
class ConfirmacaoPagamentoWidget extends StatefulWidget {
  const ConfirmacaoPagamentoWidget({
    super.key,
    this.metodoPagamento,
    this.numeroPedido,
    this.restauranteLatLng,
    this.clienteLatLng,
    this.pedidoCriadoEm,
    this.tempoEstimadoMinutos,
  });

  final String? metodoPagamento;
  final String? numeroPedido;
  final LatLng? restauranteLatLng;
  final LatLng? clienteLatLng;
  final DateTime? pedidoCriadoEm;
  final int? tempoEstimadoMinutos;

  static String routeName = 'ConfirmacaoPagamento';
  static String routePath = '/confirmacao-pagamento';

  @override
  State<ConfirmacaoPagamentoWidget> createState() =>
      _ConfirmacaoPagamentoWidgetState();
}

class _ConfirmacaoPagamentoWidgetState extends State<ConfirmacaoPagamentoWidget>
    with RouteAware {
  late ConfirmacaoPagamentoModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => ConfirmacaoPagamentoModel());
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);

    _model.dispose();

    super.dispose();
  }

  @override
  void didUpdateWidget(ConfirmacaoPagamentoWidget oldWidget) {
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

  @override
  Widget build(BuildContext context) {
    DebugFlutterFlowModelContext.maybeOf(context)
        ?.parentModelCallback
        ?.call(_model);

    return /*ff:Scaffold_fhah2ilk*/ GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: const Color(0xFFF6F7F9),
        body: SafeArea(
          top: true,
          bottom: false,
          child: /*ff:Container_o07h98r9*/
              custom_widgets.ConfirmacaoPagamentoSaborLocal(
            width: double.infinity,
            height: double.infinity,
            metodoPagamento: widget.metodoPagamento,
            numeroPedido: widget.numeroPedido,
            restauranteLatLng: widget.restauranteLatLng,
            clienteLatLng: widget.clienteLatLng,
            pedidoCriadoEm: widget.pedidoCriadoEm,
            tempoEstimadoMinutos: widget.tempoEstimadoMinutos,
          ),
        ),
      ),
    );
  }
}
