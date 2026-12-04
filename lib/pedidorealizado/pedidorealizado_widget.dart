import '/flutter_flow/ff_builtin_enums.dart';
import '/flutter_flow/flutter_flow_animations.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:math';
import 'dart:ui';
import '/index.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'pedidorealizado_model.dart';
export 'pedidorealizado_model.dart';

class PedidorealizadoWidget extends StatefulWidget {
  const PedidorealizadoWidget({super.key});

  static String routeName = 'pedidorealizado';
  static String routePath = '/pedidorealizado';

  @override
  State<PedidorealizadoWidget> createState() => _PedidorealizadoWidgetState();
}

class _PedidorealizadoWidgetState extends State<PedidorealizadoWidget>
    with TickerProviderStateMixin, RouteAware {
  late PedidorealizadoModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  final animationsMap = <String, AnimationInfo>{};

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => PedidorealizadoModel());

    animationsMap.addAll({
      'imageOnPageLoadAnimation': AnimationInfo(
        trigger: AnimationTrigger.onPageLoad,
        effectsBuilder: () => [
          FadeEffect(
            curve: Curves.easeInOut,
            delay: 100.0.ms,
            duration: 1000.0.ms,
            begin: 0.0,
            end: 1.0,
          ),
        ],
      ),
    });
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);

    _model.dispose();

    super.dispose();
  }

  @override
  void didUpdateWidget(PedidorealizadoWidget oldWidget) {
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

    return /*ff:Scaffold_tnvcbp46*/ GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
        body: SafeArea(
          top: true,
          child: /*ff:Container_h46o81j0*/ Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              color: FlutterFlowTheme.of(context).primaryBackground,
            ),
            alignment: AlignmentDirectional(0.0, 0.0),
            child: SingleChildScrollView(
              padding: EdgeInsetsDirectional.fromSTEB(20.0, 24.0, 20.0, 24.0),
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: FlutterFlowTheme.of(context).secondaryBackground,
                  boxShadow: [
                    BoxShadow(
                      blurRadius: 10.0,
                      color: Color(0x0D000000),
                      offset: Offset(
                        0.0,
                        4.0,
                      ),
                    )
                  ],
                  borderRadius: BorderRadius.circular(20.0),
                  border: Border.all(
                    color: FlutterFlowTheme.of(context).alternate,
                    width: 1.0,
                  ),
                ),
                child: /*ff:Column_sbv26tvz*/ Padding(
                  padding:
                      EdgeInsetsDirectional.fromSTEB(24.0, 28.0, 24.0, 28.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: (FFMainAxisAlignment.start).flutterValue,
                    crossAxisAlignment:
                        (FFCrossAxisAlignment.center).flutterValue,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      /*ff:Image_9g9yd500*/ ClipRRect(
                        borderRadius: BorderRadius.circular(16.0),
                        child: Image.asset(
                          'assets/images/pedido_realizado.png',
                          width: 240.0,
                          height: 210.0,
                          fit: BoxFit.cover,
                        ),
                      ).animateOnPageLoad(
                          animationsMap['imageOnPageLoadAnimation']!),
                      /*ff:Text_3xpwi5x9*/ Text(
                        'Pedido realizado com sucesso!',
                        textAlign: TextAlign.center,
                        style:
                            FlutterFlowTheme.of(context).headlineSmall.override(
                                  font: GoogleFonts.acme(
                                    fontWeight: FlutterFlowTheme.of(context)
                                        .headlineSmall
                                        .fontWeight,
                                    fontStyle: FlutterFlowTheme.of(context)
                                        .headlineSmall
                                        .fontStyle,
                                  ),
                                  color: FlutterFlowTheme.of(context).primary,
                                  letterSpacing: 0.0,
                                  fontWeight: FlutterFlowTheme.of(context)
                                      .headlineSmall
                                      .fontWeight,
                                  fontStyle: FlutterFlowTheme.of(context)
                                      .headlineSmall
                                      .fontStyle,
                                ),
                      ),
                      /*ff:Text_3difw330*/ Text(
                        'Seu sabor mineiro, dentro da capital — já estamos preparando tudo com carinho.',
                        textAlign: TextAlign.center,
                        style: FlutterFlowTheme.of(context).bodyMedium.override(
                              font: GoogleFonts.inter(
                                fontWeight: FlutterFlowTheme.of(context)
                                    .bodyMedium
                                    .fontWeight,
                                fontStyle: FlutterFlowTheme.of(context)
                                    .bodyMedium
                                    .fontStyle,
                              ),
                              color: FlutterFlowTheme.of(context).primaryText,
                              letterSpacing: 0.0,
                              fontWeight: FlutterFlowTheme.of(context)
                                  .bodyMedium
                                  .fontWeight,
                              fontStyle: FlutterFlowTheme.of(context)
                                  .bodyMedium
                                  .fontStyle,
                            ),
                      ),
                      /*ff:Button_0osrncu1*/ FFButtonWidget(
                        onPressed: () async {
                          final estado = FFAppState();
                          final ativos = estado.pedidosAtivos;
                          if (ativos.isEmpty) {
                            context.goNamed('MeusPedidos');
                            return;
                          }
                          final p = ativos.first;
                          final tsMs = FFAppState.parseDataHoraPedidoMs(
                            p['timestamp'] ?? p['timestampInicio'],
                          );
                          final criado = tsMs > 0
                              ? DateTime.fromMillisecondsSinceEpoch(tsMs)
                              : DateTime.now();
                          final numero =
                              (p['id'] ?? p['pedidoId'] ?? '').toString().trim();
                          final tempoMin = (p['tempoEstimadoMinutos'] is num)
                              ? (p['tempoEstimadoMinutos'] as num).toInt()
                              : estado.entregaTempoMinutos;
                          context.pushNamed(
                            RastreioPedidoWidget.routeName,
                            queryParameters: {
                              if (numero.isNotEmpty)
                                'pedidoId': serializeParam(
                                  numero,
                                  ParamType.String,
                                ),
                              'pedidoCriadoEm': serializeParam(
                                criado,
                                ParamType.DateTime,
                              ),
                              'tempoEstimadoMinutos': serializeParam(
                                tempoMin,
                                ParamType.int,
                              ),
                              'isEntregue': serializeParam(
                                false,
                                ParamType.bool,
                              ),
                              'isPedidoAtivo': serializeParam(
                                true,
                                ParamType.bool,
                              ),
                            }.withoutNulls,
                          );
                        },
                        text: 'Acompanhar entrega no mapa',
                        options: FFButtonOptions(
                          width: double.infinity,
                          height: 50.0,
                          padding: EdgeInsetsDirectional.fromSTEB(
                              0.0, 0.0, 0.0, 0.0),
                          iconPadding: EdgeInsetsDirectional.fromSTEB(
                              0.0, 0.0, 0.0, 0.0),
                          color: FlutterFlowTheme.of(context).primary,
                          textStyle: GoogleFonts.inter(
                            color: FlutterFlowTheme.of(context).info,
                            fontSize: 15.0,
                            fontWeight: FontWeight.w700,
                          ),
                          borderRadius: BorderRadius.circular(14.0),
                        ),
                      ),
                      SizedBox(
                        width: double.infinity,
                        height: 46.0,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor:
                                FlutterFlowTheme.of(context).primary,
                            side: BorderSide(
                              color: FlutterFlowTheme.of(context).primary,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14.0),
                            ),
                          ),
                          onPressed: () =>
                              context.goNamed(HomePageWidget.routeName),
                          child: Text(
                            'Voltar ao início',
                            style: GoogleFonts.inter(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ].divide(SizedBox(height: 14.0)),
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
