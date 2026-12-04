import '/flutter_flow/ff_builtin_enums.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/custom_code/actions/index.dart' as actions;
import '/custom_code/widgets/index.dart' as custom_widgets;
import '/services/entrega_calculator.dart';
import '/services/perfil_usuario_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'home_page_model.dart';
export 'home_page_model.dart';

/// Home page
class HomePageWidget extends StatefulWidget {
  const HomePageWidget({super.key});

  static String routeName = 'HomePage';
  static String routePath = '/homePage';

  @override
  State<HomePageWidget> createState() => _HomePageWidgetState();
}

class _HomePageWidgetState extends State<HomePageWidget> with RouteAware {
  static const Color _verdeBaseCurva = Color(0xFF142E13);
  static const Color _fundoGelo = Color(0xFFF6F7F9);

  late HomePageModel _model;
  final TextEditingController _buscaController = TextEditingController();

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => HomePageModel());
    actions.sincronizarEnderecoUsuario().then((_) {
      EntregaCalculator.calcularParaEnderecoAtivo();
    });
    PerfilUsuarioService.sincronizarPerfilXano();
    PerfilUsuarioService.garantirFotoPersistidaCarregada();
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    _buscaController.dispose();

    _model.dispose();

    super.dispose();
  }

  @override
  void didUpdateWidget(HomePageWidget oldWidget) {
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
    debugLogWidgetClass(_model);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
          FocusManager.instance.primaryFocus?.unfocus();
        },
        child: Scaffold(
          key: scaffoldKey,
          backgroundColor: _fundoGelo,
          drawerScrimColor: Colors.black.withValues(alpha: 0.45),
          drawer: custom_widgets.DrawerPerfilSaborMineiro(
            hostContext: context,
          ),
          body: Stack(
            children: [
              Column(
                mainAxisSize: MainAxisSize.max,
                children: [
                  custom_widgets.CabecalhoEnderecoHomeSaborMineiro(
                    width: double.infinity,
                    buscaController: _buscaController,
                    onAbrirMenuPerfil: () =>
                        scaffoldKey.currentState?.openDrawer(),
                  ),
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      color: _verdeBaseCurva,
                      child: ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(24.0),
                        ),
                        child: Container(
                          width: double.infinity,
                          color: _fundoGelo,
                          child: AnimatedBuilder(
                            animation: FFAppState(),
                            builder: (context, _) {
                              final estado = FFAppState();
                              final temItensSacola =
                                  estado.carrinhoItens.isNotEmpty;
                              final qtdPedidosAtivos =
                                  estado.pedidosAtivos.length;
                              final temPedidoAtivo = qtdPedidosAtivos > 0;
                              final safeBottom =
                                  MediaQuery.paddingOf(context).bottom;
                              final double paddingInferior = 120.0 +
                                  safeBottom +
                                  (temItensSacola ? 96.0 : 0.0) +
                                  (temPedidoAtivo
                                      ? (qtdPedidosAtivos > 1 ? 128.0 : 108.0)
                                      : 0.0);
                              return SingleChildScrollView(
                                physics: const BouncingScrollPhysics(
                                  parent: AlwaysScrollableScrollPhysics(),
                                ),
                                padding: EdgeInsetsDirectional.fromSTEB(
                                  16.0,
                                  14.0,
                                  16.0,
                                  paddingInferior,
                                ),
                                child: custom_widgets.HomeConteudoSaborLocal(
                                  width: double.infinity,
                                  buscaController: _buscaController,
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const Positioned(
                left: 0.0,
                right: 0.0,
                bottom: 0.0,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    custom_widgets.SacolaFlutuanteSaborMineiro(
                      width: double.infinity,
                    ),
                    custom_widgets.PedidoAtivoFlutuanteKeeta(
                      width: double.infinity,
                    ),
                    custom_widgets.BarraNavegacaoBolhaSaborLocal(
                      width: double.infinity,
                      abaAtiva: 'inicio',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
