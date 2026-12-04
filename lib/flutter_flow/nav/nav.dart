import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:page_transition/page_transition.dart';
import 'package:provider/provider.dart';

import '/auth/custom_auth/auth_util.dart';
import '/auth/custom_auth/custom_auth_user_provider.dart';
import '/custom_code/widgets/face_id_gate_sabor_local.dart';

import '/main.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/lat_lng.dart';
import '/flutter_flow/place.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'serialization_util.dart';

import '/index.dart';

export 'package:go_router/go_router.dart';
export 'serialization_util.dart';

const kTransitionInfoKey = '__transition_info__';

GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

const debugRouteLinkMap = {
  '/loginPage':
      'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=uiBuilder&page=LoginPage',
  '/verificaoPage':
      'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=uiBuilder&page=VerificaoPage',
  '/cadastroEnderecoPage':
      'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=uiBuilder&page=CadastroEnderecoPage',
  '/cadastroPessoalPage':
      'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=uiBuilder&page=CadastroPessoalPage',
  '/splashPage':
      'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=uiBuilder&page=SplashPage',
  '/homePage':
      'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=uiBuilder&page=HomePage',
  '/cardapio':
      'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=uiBuilder&page=cardapio',
  '/descricao':
      'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=uiBuilder&page=descricao',
  '/pagamento':
      'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=uiBuilder&page=Pagamento',
  '/pedidorealizado':
      'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=uiBuilder&page=pedidorealizado',
  '/carrinho':
      'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=uiBuilder&page=carrinho',
  '/meusPedidos':
      'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=uiBuilder&page=MeusPedidos',
  '/cupons':
      'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=uiBuilder&page=cupons',
  '/perfil':
      'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=uiBuilder&page=Perfil',
  '/confirmacao-pagamento':
      'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=uiBuilder&page=ConfirmacaoPagamento',
  '/rastreio-pedido':
      'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=uiBuilder&page=RastreioPedido'
};

class AppStateNotifier extends ChangeNotifier {
  AppStateNotifier._();

  static AppStateNotifier? _instance;
  static AppStateNotifier get instance => _instance ??= AppStateNotifier._();

  LoginAuthUser? initialUser;
  LoginAuthUser? user;
  bool showSplashImage = true;
  String? _redirectLocation;

  /// Determines whether the app will refresh and build again when a sign
  /// in or sign out happens. This is useful when the app is launched or
  /// on an unexpected logout. However, this must be turned off when we
  /// intend to sign in/out and then navigate or perform any actions after.
  /// Otherwise, this will trigger a refresh and interrupt the action(s).
  bool notifyOnAuthChange = true;

  bool get loading => user == null || showSplashImage;
  bool get loggedIn => user?.loggedIn ?? false;
  bool get initiallyLoggedIn => initialUser?.loggedIn ?? false;
  bool get shouldRedirect => loggedIn && _redirectLocation != null;
  bool get requerDesbloqueioBiometrico =>
      loggedIn &&
      authManager.manterConectado &&
      !authManager.biometriaVerificadaNaSessao;

  void confirmarDesbloqueioBiometrico() {
    authManager.biometriaVerificadaNaSessao = true;
    notifyListeners();
  }

  String getRedirectLocation() => _redirectLocation!;
  bool hasRedirect() => _redirectLocation != null;
  void setRedirectLocationIfUnset(String loc) => _redirectLocation ??= loc;
  void clearRedirectLocation() => _redirectLocation = null;

  /// Mark as not needing to notify on a sign in / out when we intend
  /// to perform subsequent actions (such as navigation) afterwards.
  void updateNotifyOnAuthChange(bool notify) => notifyOnAuthChange = notify;

  void update(LoginAuthUser newUser) {
    final shouldUpdate =
        user?.uid == null || newUser.uid == null || user?.uid != newUser.uid;
    initialUser ??= newUser;
    user = newUser;
    // Refresh the app on auth change unless explicitly marked otherwise.
    // No need to update unless the user has changed.
    if (notifyOnAuthChange && shouldUpdate) {
      notifyListeners();
    }
    // Once again mark the notifier as needing to update on auth change
    // (in order to catch sign in / out events).
    updateNotifyOnAuthChange(true);
  }

  void stopShowingSplashImage() {
    showSplashImage = false;
    notifyListeners();
  }
}

Widget _resolverPaginaInicial(AppStateNotifier appStateNotifier) {
  if (appStateNotifier.loggedIn) {
    if (appStateNotifier.requerDesbloqueioBiometrico) {
      return const FaceIdGateSaborLocal();
    }
    return HomePageWidget();
  }
  if (authManager.exigirLoginPorLogoutAutomatico) {
    return LoginPageWidget();
  }
  return SplashPageWidget();
}

GoRouter createRouter(AppStateNotifier appStateNotifier) => GoRouter(
      initialLocation: '/',
      debugLogDiagnostics: true,
      refreshListenable: appStateNotifier,
      navigatorKey: appNavigatorKey,
      errorBuilder: (context, state) =>
          _resolverPaginaInicial(appStateNotifier),
      routes: [
        FFRoute(
          name: '_initialize',
          path: '/',
          builder: (context, _) => _resolverPaginaInicial(appStateNotifier),
        ),
        FFRoute(
          name: LoginPageWidget.routeName,
          path: LoginPageWidget.routePath,
          builder: (context, params) => LoginPageWidget(),
        ),
        FFRoute(
          name: VerificaoPageWidget.routeName,
          path: VerificaoPageWidget.routePath,
          builder: (context, params) => VerificaoPageWidget(
            email: params.getParam(
              'email',
              ParamType.String,
            ),
          ),
        ),
        FFRoute(
          name: CadastroEnderecoPageWidget.routeName,
          path: CadastroEnderecoPageWidget.routePath,
          builder: (context, params) => CadastroEnderecoPageWidget(),
        ),
        FFRoute(
          name: CadastroPessoalPageWidget.routeName,
          path: CadastroPessoalPageWidget.routePath,
          builder: (context, params) => CadastroPessoalPageWidget(),
        ),
        FFRoute(
          name: SplashPageWidget.routeName,
          path: SplashPageWidget.routePath,
          builder: (context, params) => SplashPageWidget(),
        ),
        FFRoute(
          name: HomePageWidget.routeName,
          path: HomePageWidget.routePath,
          noTransition: true,
          builder: (context, params) => HomePageWidget(),
        ),
        FFRoute(
          name: CardapioWidget.routeName,
          path: CardapioWidget.routePath,
          noTransition: true,
          builder: (context, params) => CardapioWidget(
            categoriaInicial: params.getParam(
              'categoriaInicial',
              ParamType.String,
            ),
          ),
        ),
        FFRoute(
          name: DescricaoWidget.routeName,
          path: DescricaoWidget.routePath,
          builder: (context, params) => DescricaoWidget(
            produto: params.getParam(
              'produto',
              ParamType.JSON,
            ),
          ),
        ),
        FFRoute(
          name: PagamentoWidget.routeName,
          path: PagamentoWidget.routePath,
          builder: (context, params) => PagamentoWidget(
            apenasCadastro: params.getParam(
              'apenasCadastro',
              ParamType.bool,
            ),
          ),
        ),
        FFRoute(
          name: PedidorealizadoWidget.routeName,
          path: PedidorealizadoWidget.routePath,
          builder: (context, params) => PedidorealizadoWidget(),
        ),
        FFRoute(
          name: CarrinhoWidget.routeName,
          path: CarrinhoWidget.routePath,
          builder: (context, params) => CarrinhoWidget(),
        ),
        FFRoute(
          name: MeusPedidosWidget.routeName,
          path: MeusPedidosWidget.routePath,
          requireAuth: true,
          noTransition: true,
          builder: (context, params) => MeusPedidosWidget(),
        ),
        FFRoute(
          name: CuponsWidget.routeName,
          path: CuponsWidget.routePath,
          builder: (context, params) => CuponsWidget(),
        ),
        FFRoute(
          name: PerfilWidget.routeName,
          path: PerfilWidget.routePath,
          noTransition: true,
          builder: (context, params) => PerfilWidget(),
        ),
        FFRoute(
          name: ConfirmacaoPagamentoWidget.routeName,
          path: ConfirmacaoPagamentoWidget.routePath,
          builder: (context, params) => ConfirmacaoPagamentoWidget(
            metodoPagamento: params.getParam(
              'metodoPagamento',
              ParamType.String,
            ),
            numeroPedido: params.getParam(
              'numeroPedido',
              ParamType.String,
            ),
            restauranteLatLng: params.getParam(
              'restauranteLatLng',
              ParamType.LatLng,
            ),
            clienteLatLng: params.getParam(
              'clienteLatLng',
              ParamType.LatLng,
            ),
            pedidoCriadoEm: params.getParam(
              'pedidoCriadoEm',
              ParamType.DateTime,
            ),
            tempoEstimadoMinutos: params.getParam(
              'tempoEstimadoMinutos',
              ParamType.int,
            ),
          ),
        ),
        FFRoute(
          name: RastreioPedidoWidget.routeName,
          path: RastreioPedidoWidget.routePath,
          builder: (context, params) => RastreioPedidoWidget(
            restauranteLatLng: params.getParam(
              'restauranteLatLng',
              ParamType.LatLng,
            ),
            clienteLatLng: params.getParam(
              'clienteLatLng',
              ParamType.LatLng,
            ),
            pedidoCriadoEm: params.getParam(
              'pedidoCriadoEm',
              ParamType.DateTime,
            ),
            tempoEstimadoMinutos: params.getParam(
              'tempoEstimadoMinutos',
              ParamType.int,
            ),
            pedidoId: params.getParam(
              'pedidoId',
              ParamType.String,
            ),
            status: params.getParam(
              'status',
              ParamType.String,
            ),
            dataHora: params.getParam(
              'dataHora',
              ParamType.String,
            ),
            valorTotal: params.getParam(
              'valorTotal',
              ParamType.double,
            ),
            resumoItens: params.getParam(
              'resumoItens',
              ParamType.String,
            ),
            isEntregue: params.getParam(
              'isEntregue',
              ParamType.bool,
            ),
            isPedidoAtivo: params.getParam(
              'isPedidoAtivo',
              ParamType.bool,
            ),
          ),
        )
      ].map((r) => r.toRoute(appStateNotifier)).toList(),
      observers: ffNavigatorObservers,
    );

extension NavParamExtensions on Map<String, String?> {
  Map<String, String> get withoutNulls => Map.fromEntries(
        entries
            .where((e) => e.value != null)
            .map((e) => MapEntry(e.key, e.value!)),
      );
}

extension NavigationExtensions on BuildContext {
  void goNamedAuth(
    String name,
    bool mounted, {
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, String> queryParameters = const <String, String>{},
    Object? extra,
    bool ignoreRedirect = false,
  }) =>
      !mounted || GoRouter.of(this).shouldRedirect(ignoreRedirect)
          ? null
          : goNamed(
              name,
              pathParameters: pathParameters,
              queryParameters: queryParameters,
              extra: extra,
            );

  void pushNamedAuth(
    String name,
    bool mounted, {
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, String> queryParameters = const <String, String>{},
    Object? extra,
    bool ignoreRedirect = false,
  }) =>
      !mounted || GoRouter.of(this).shouldRedirect(ignoreRedirect)
          ? null
          : pushNamed(
              name,
              pathParameters: pathParameters,
              queryParameters: queryParameters,
              extra: extra,
            );

  void safePop() {
    // If there is only one route on the stack, navigate to the initial
    // page instead of popping.
    if (canPop()) {
      pop();
    } else {
      go('/');
    }
  }
}

extension GoRouterExtensions on GoRouter {
  AppStateNotifier get appState => AppStateNotifier.instance;
  void prepareAuthEvent([bool ignoreRedirect = false]) =>
      appState.hasRedirect() && !ignoreRedirect
          ? null
          : appState.updateNotifyOnAuthChange(false);
  bool shouldRedirect(bool ignoreRedirect) =>
      !ignoreRedirect && appState.hasRedirect();
  void clearRedirectLocation() => appState.clearRedirectLocation();
  void setRedirectLocationIfUnset(String location) =>
      appState.updateNotifyOnAuthChange(false);
}

extension _GoRouterStateExtensions on GoRouterState {
  Map<String, dynamic> get extraMap =>
      extra != null ? extra as Map<String, dynamic> : {};
  Map<String, dynamic> get allParams => <String, dynamic>{}
    ..addAll(pathParameters)
    ..addAll(uri.queryParameters)
    ..addAll(extraMap);
  TransitionInfo get transitionInfo => extraMap.containsKey(kTransitionInfoKey)
      ? extraMap[kTransitionInfoKey] as TransitionInfo
      : TransitionInfo.appDefault();
}

class FFParameters {
  FFParameters(this.state, [this.asyncParams = const {}]);

  final GoRouterState state;
  final Map<String, Future<dynamic> Function(String)> asyncParams;

  Map<String, dynamic> futureParamValues = {};

  // Parameters are empty if the params map is empty or if the only parameter
  // present is the special extra parameter reserved for the transition info.
  bool get isEmpty =>
      state.allParams.isEmpty ||
      (state.allParams.length == 1 &&
          state.extraMap.containsKey(kTransitionInfoKey));
  bool isAsyncParam(MapEntry<String, dynamic> param) =>
      asyncParams.containsKey(param.key) && param.value is String;
  bool get hasFutures => state.allParams.entries.any(isAsyncParam);
  Future<bool> completeFutures() => Future.wait(
        state.allParams.entries.where(isAsyncParam).map(
          (param) async {
            final doc = await asyncParams[param.key]!(param.value)
                .onError((_, __) => null);
            if (doc != null) {
              futureParamValues[param.key] = doc;
              return true;
            }
            return false;
          },
        ),
      ).onError((_, __) => [false]).then((v) => v.every((e) => e));

  dynamic getParam<T>(
    String paramName,
    ParamType type, {
    bool isList = false,
  }) {
    if (futureParamValues.containsKey(paramName)) {
      return futureParamValues[paramName];
    }
    if (!state.allParams.containsKey(paramName)) {
      return null;
    }
    final param = state.allParams[paramName];
    // Got parameter from `extras`, so just directly return it.
    if (param is! String) {
      return param;
    }
    // Return serialized value.
    return deserializeParam<T>(
      param,
      type,
      isList,
    );
  }
}

class FFRoute {
  const FFRoute({
    required this.name,
    required this.path,
    required this.builder,
    this.requireAuth = false,
    this.noTransition = false,
    this.asyncParams = const {},
    this.routes = const [],
  });

  final String name;
  final String path;
  final bool requireAuth;
  final bool noTransition;
  final Map<String, Future<dynamic> Function(String)> asyncParams;
  final Widget Function(BuildContext, FFParameters) builder;
  final List<GoRoute> routes;

  GoRoute toRoute(AppStateNotifier appStateNotifier) => GoRoute(
        name: name,
        path: path,
        redirect: (context, state) {
          if (appStateNotifier.shouldRedirect) {
            final redirectLocation = appStateNotifier.getRedirectLocation();
            appStateNotifier.clearRedirectLocation();
            return redirectLocation;
          }

          if (requireAuth && !appStateNotifier.loggedIn) {
            appStateNotifier.setRedirectLocationIfUnset(state.uri.toString());
            return '/splashPage';
          }
          return null;
        },
        pageBuilder: (context, state) {
          fixStatusBarOniOS16AndBelow(context);
          final ffParams = FFParameters(state, asyncParams);
          final page = ffParams.hasFutures
              ? FutureBuilder(
                  future: ffParams.completeFutures(),
                  builder: (context, _) => builder(context, ffParams),
                )
              : builder(context, ffParams);
          final child = appStateNotifier.loading
              ? const Scaffold(
                  backgroundColor: Color(0xFFF6F7F9),
                  body: Center(
                    child: _SaborMineiroSplashMinimo(),
                  ),
                )
              : page;

          final transitionInfo = state.transitionInfo;
          if (noTransition && !transitionInfo.hasTransition) {
            return NoTransitionPage(
              key: state.pageKey,
              name: state.name,
              child: child,
            );
          }
          return transitionInfo.hasTransition
              ? CustomTransitionPage(
                  key: state.pageKey,
                  name: state.name,
                  child: child,
                  transitionDuration: transitionInfo.duration,
                  transitionsBuilder:
                      (context, animation, secondaryAnimation, child) =>
                          PageTransition(
                    type: transitionInfo.transitionType,
                    duration: transitionInfo.duration,
                    reverseDuration: transitionInfo.duration,
                    alignment: transitionInfo.alignment,
                    curve: transitionInfo.transitionType ==
                            PageTransitionType.scale
                        ? const Interval(0.0, 0.5)
                        : Curves.linear,
                    child: child,
                  ).buildTransitions(
                    context,
                    animation,
                    secondaryAnimation,
                    child,
                  ),
                )
              : MaterialPage(
                  key: state.pageKey, name: state.name, child: child);
        },
        routes: routes,
      );
}

class TransitionInfo {
  const TransitionInfo({
    required this.hasTransition,
    this.transitionType = PageTransitionType.fade,
    this.duration = const Duration(milliseconds: 300),
    this.alignment,
  });

  final bool hasTransition;
  final PageTransitionType transitionType;
  final Duration duration;
  final Alignment? alignment;

  static TransitionInfo appDefault() => TransitionInfo(hasTransition: false);
}

class RootPageContext {
  const RootPageContext(this.isRootPage, [this.errorRoute]);
  final bool isRootPage;
  final String? errorRoute;

  static bool isInactiveRootPage(BuildContext context) {
    final rootPageContext = context.read<RootPageContext?>();
    final isRootPage = rootPageContext?.isRootPage ?? false;
    final location = GoRouterState.of(context).uri.toString();
    return isRootPage &&
        location != '/' &&
        location != rootPageContext?.errorRoute;
  }

  static Widget wrap(Widget child, {String? errorRoute}) => Provider.value(
        value: RootPageContext(true, errorRoute),
        child: child,
      );
}

extension GoRouterLocationExtension on GoRouter {
  String getCurrentLocation() {
    final RouteMatch lastMatch = routerDelegate.currentConfiguration.last;
    final RouteMatchList matchList = lastMatch is ImperativeRouteMatch
        ? lastMatch.matches
        : routerDelegate.currentConfiguration;
    return matchList.uri.toString();
  }
}

class _SaborMineiroSplashMinimo extends StatelessWidget {
  const _SaborMineiroSplashMinimo();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 96,
      height: 96,
      decoration: BoxDecoration(
        color: const Color(0xFFFAF6EE),
        shape: BoxShape.circle,
        border: Border.all(
          color: const Color(0xFFE89B25).withValues(alpha: 0.40),
          width: 1.8,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        'assets/images/sabor_local_recortado.png',
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
      ),
    );
  }
}
