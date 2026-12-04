import '/flutter_flow/flutter_flow_util.dart';
import '/custom_code/widgets/index.dart' as custom_widgets;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'rastreio_pedido_model.dart';
export 'rastreio_pedido_model.dart';

/// DSL page RastreioPedido
class RastreioPedidoWidget extends StatefulWidget {
  const RastreioPedidoWidget({
    super.key,
    this.restauranteLatLng,
    this.clienteLatLng,
    this.pedidoCriadoEm,
    this.tempoEstimadoMinutos,
    this.pedidoId,
    this.status,
    this.dataHora,
    this.valorTotal,
    this.resumoItens,
    this.isEntregue,
    this.isPedidoAtivo,
  });

  final LatLng? restauranteLatLng;
  final LatLng? clienteLatLng;
  final DateTime? pedidoCriadoEm;
  final int? tempoEstimadoMinutos;
  final String? pedidoId;
  final String? status;
  final String? dataHora;
  final double? valorTotal;
  final String? resumoItens;
  final bool? isEntregue;
  final bool? isPedidoAtivo;

  static String routeName = 'RastreioPedido';
  static String routePath = '/rastreio-pedido';

  @override
  State<RastreioPedidoWidget> createState() => _RastreioPedidoWidgetState();
}

class _RastreioPedidoWidgetState extends State<RastreioPedidoWidget>
    with RouteAware {
  late RastreioPedidoModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => RastreioPedidoModel());
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);

    _model.dispose();

    super.dispose();
  }

  @override
  void didUpdateWidget(RastreioPedidoWidget oldWidget) {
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

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
          FocusManager.instance.primaryFocus?.unfocus();
        },
        child: Scaffold(
          key: scaffoldKey,
          backgroundColor: const Color(0xFFF6F7F9),
          body: custom_widgets.MapaRastreioPedido(
            width: double.infinity,
            height: double.infinity,
            restauranteLatLng: widget.restauranteLatLng,
            clienteLatLng: widget.clienteLatLng,
            pedidoCriadoEm: widget.pedidoCriadoEm,
            tempoEstimadoMinutos: widget.tempoEstimadoMinutos,
            pedidoId: widget.pedidoId,
            status: widget.status,
            dataHora: widget.dataHora,
            valorTotal: widget.valorTotal,
            resumoItens: widget.resumoItens,
            isEntregue: widget.isEntregue,
            isPedidoAtivo: widget.isPedidoAtivo,
          ),
        ),
      ),
    );
  }
}
