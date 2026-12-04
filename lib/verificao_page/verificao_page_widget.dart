import '/auth/brevo_otp_service.dart';
import '/auth/custom_auth/auth_util.dart';
import '/backend/api_requests/api_calls.dart';
import '/cadastro_pessoal_page/dados_cadastro_pendente.dart';
import '/custom_code/actions/index.dart' as actions;
import '/flutter_flow/ff_builtin_enums.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/index.dart';
import '/services/perfil_usuario_service.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'verificao_page_model.dart';
export 'verificao_page_model.dart';

/// Pagina de Verificação
class VerificaoPageWidget extends StatefulWidget {
  const VerificaoPageWidget({
    super.key,
    required this.email,
    this.dadosCadastroPendente,
  });

  final String? email;
  final DadosCadastroPendente? dadosCadastroPendente;

  static String routeName = 'VerificaoPage';
  static String routePath = '/verificaoPage';

  @override
  State<VerificaoPageWidget> createState() => _VerificaoPageWidgetState();
}

class _VerificaoPageWidgetState extends State<VerificaoPageWidget>
    with RouteAware {
  late VerificaoPageModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();
  bool _verificando = false;
  bool _reenviando = false;
  String? _mensagemErro;

  bool _ehErroXano(ApiCallResponse resp) {
    if (!resp.succeeded) return true;
    final body = resp.jsonBody;
    if (body is Map) {
      final code = (body['code'] ?? '').toString().trim().toUpperCase();
      if (code.startsWith('ERROR')) return true;
      final err = body['error'];
      if (err != null && err != false && err.toString().trim().isNotEmpty) {
        return true;
      }
      if (body['success'] == false || body['valido'] == false) return true;
    }
    return false;
  }

  String _extrairMensagemErroXano(ApiCallResponse resp, String fallback) {
    final body = resp.jsonBody;
    if (body is Map) {
      final msg = (body['message'] ?? '').toString().trim();
      if (msg.isNotEmpty && msg.toLowerCase() != 'null') return msg;
      final payload = body['payload'];
      if (payload is String &&
          payload.trim().isNotEmpty &&
          payload.trim().toLowerCase() != 'null') {
        return payload.trim();
      }
      if (payload is Map) {
        final pMsg =
            (payload['message'] ?? payload['error'] ?? '').toString().trim();
        if (pMsg.isNotEmpty && pMsg.toLowerCase() != 'null') return pMsg;
      }
      final err = (body['error'] ?? '').toString().trim();
      if (err.isNotEmpty && err.toLowerCase() != 'null') return err;
    }
    final rawTxt = resp.bodyText.trim();
    if (rawTxt.isNotEmpty && !rawTxt.startsWith('<')) {
      try {
        final dec = jsonDecode(rawTxt);
        if (dec is Map) {
          final msg =
              (dec['message'] ?? dec['payload'] ?? dec['error'] ?? '')
                  .toString()
                  .trim();
          if (msg.isNotEmpty && msg.toLowerCase() != 'null') return msg;
        }
      } catch (_) {
        if (rawTxt.length <= 180) return rawTxt;
      }
    }
    return fallback;
  }

  Future<void> _confirmarCodigo() async {
    if (_verificando) return;
    FocusScope.of(context).unfocus();

    final codigoLimpo = _model.textController.text
        .replaceAll(RegExp(r'\D'), '')
        .trim();
    if (codigoLimpo.length != 6) {
      const msg = 'Digite o código de 6 dígitos enviado para o seu e-mail.';
      safeSetState(() => _mensagemErro = msg);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: FlutterFlowTheme.of(context).error,
            content: Text(
              msg,
              style: TextStyle(color: FlutterFlowTheme.of(context).info),
            ),
          ),
        );
      return;
    }

    final dados = widget.dadosCadastroPendente;
    if (dados != null) {
      safeSetState(() {
        _verificando = true;
        _mensagemErro = null;
      });
      try {
        final cadastroResp = await CadastrarUsuarioCall.call(
          name: dados.nome,
          email: dados.email,
          cpf: dados.cpf,
          celular: dados.celular,
          password: dados.senha,
          cep: dados.cep,
          rua: dados.rua,
          numero: dados.numero,
          complemento: dados.complemento,
          bairro: dados.bairro,
          cidade: dados.cidade,
          estado: dados.estado,
          verificationCode: codigoLimpo,
        );

        if (!mounted) return;
        if (_ehErroXano(cadastroResp)) {
          final msgErro = _extrairMensagemErroXano(
            cadastroResp,
            'Código inválido ou expirado. Verifique os 6 dígitos e tente novamente.',
          );
          safeSetState(() => _mensagemErro = msgErro);
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                behavior: SnackBarBehavior.floating,
                backgroundColor: FlutterFlowTheme.of(context).error,
                content: Text(
                  msgErro,
                  style: TextStyle(color: FlutterFlowTheme.of(context).info),
                ),
              ),
            );
          return;
        }

        // HTTP 200: código confirmado e usuário criado no banco.
        // Somente agora salvamos sessão, dados do usuário e endereço no aparelho.
        final cadastroJson = cadastroResp.jsonBody;
        final nomeCadastro =
            PerfilUsuarioService.extrairNomeDePayload(cadastroJson);
        final telCadastro =
            PerfilUsuarioService.extrairTelefoneDePayload(cadastroJson);
        final idCadastro =
            PerfilUsuarioService.extrairUserIdDePayload(cadastroJson);
        final tokenCadastroRaw = (getJsonField(
                  (cadastroJson ?? ''),
                  r'''$.authToken''',
                ) ??
                getJsonField(
                  (cadastroJson ?? ''),
                  r'''$.token''',
                ) ??
                '')
            .toString()
            .trim();
        final tokenCadastro =
            tokenCadastroRaw.toLowerCase() == 'null' ? '' : tokenCadastroRaw;
        String authUid = idCadastro != null ? idCadastro.toString() : '';

        await actions.limparSessaoAppState(context, true);
        if (!mounted) return;

        if (tokenCadastro.isNotEmpty) {
          GoRouter.of(context).prepareAuthEvent();
          await authManager.signIn(
            authenticationToken: tokenCadastro,
            authUid: authUid,
          );
          if (!mounted) return;
        }

        final nomeFinal =
            nomeCadastro.isNotEmpty ? nomeCadastro : dados.nome;
        final telFinal =
            telCadastro.isNotEmpty ? telCadastro : dados.celular;

        await actions.salvarDadosUsuarioAppState(
          context,
          nomeFinal,
          dados.email,
          telFinal,
        );
        await PerfilUsuarioService.persistirDadosUsuarioLocal(
          userId: idCadastro,
          nome: nomeFinal,
          email: dados.email,
          telefone: telFinal,
        );
        if (!mounted) return;

        await actions.adicionarEnderecoAppState(
          context,
          dados.cep,
          dados.rua,
          dados.numero,
          dados.bairro,
          dados.complemento,
          '',
          cidade: dados.cidade,
          estado: dados.estado,
        );

        if (tokenCadastro.isNotEmpty &&
            (nomeCadastro.isEmpty || idCadastro == null || telCadastro.isEmpty)) {
          await PerfilUsuarioService.sincronizarPerfilXano(
            forcar: true,
            tokenOverride: tokenCadastro,
          );
          if (authUid.isEmpty && FFAppState().usuarioId > 0) {
            authUid = FFAppState().usuarioId.toString();
            await authManager.signIn(
              authenticationToken: tokenCadastro,
              authUid: authUid,
            );
          }
        }

        if (!mounted) return;
        context.goNamedAuth(
          HomePageWidget.routeName,
          context.mounted,
        );
      } finally {
        if (mounted) safeSetState(() => _verificando = false);
      }
      return;
    }

    // Fallback legado caso a rota seja aberta diretamente sem dadosCadastroPendente.
    final codigoValido = BrevoOtpService.instance.verifyCode(
      widget.email ?? '',
      codigoLimpo,
    );
    if (codigoValido) {
      if (!mounted) return;
      context.pushNamed(CadastroEnderecoPageWidget.routeName);
    } else {
      if (!mounted) return;
      const msg =
          'Código inválido ou expirado. Verifique os 6 dígitos e tente novamente.';
      safeSetState(() => _mensagemErro = msg);
      await showDialog(
        context: context,
        builder: (alertDialogContext) {
          return AlertDialog(
            title: const Text('Código inválido'),
            content: const Text(msg),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(alertDialogContext),
                child: const Text('Entendi'),
              ),
            ],
          );
        },
      );
    }
  }

  Future<void> _reenviarCodigo() async {
    if (_reenviando || _verificando) return;
    final email = (widget.email ?? '').trim().toLowerCase();
    if (email.isEmpty) return;

    safeSetState(() {
      _reenviando = true;
      _mensagemErro = null;
    });

    try {
      if (widget.dadosCadastroPendente != null) {
        final resp = await EnviarCodigoCall.call(email: email);
        if (!mounted) return;
        if (_ehErroXano(resp)) {
          final msgErro = _extrairMensagemErroXano(
            resp,
            'Não foi possível reenviar o código. Tente novamente.',
          );
          safeSetState(() => _mensagemErro = msgErro);
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                behavior: SnackBarBehavior.floating,
                backgroundColor: FlutterFlowTheme.of(context).error,
                content: Text(
                  msgErro,
                  style: TextStyle(color: FlutterFlowTheme.of(context).info),
                ),
              ),
            );
        } else {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                behavior: SnackBarBehavior.floating,
                backgroundColor: FlutterFlowTheme.of(context).primary,
                content: Text(
                  'Novo código enviado para $email.',
                  style: TextStyle(color: FlutterFlowTheme.of(context).info),
                ),
              ),
            );
        }
        return;
      }

      final erroEnvio = await BrevoOtpService.instance.sendCode(email);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: erroEnvio == null
                ? FlutterFlowTheme.of(context).primary
                : FlutterFlowTheme.of(context).secondary,
            content: Text(
              erroEnvio ?? 'Novo código enviado para $email.',
              style: TextStyle(color: FlutterFlowTheme.of(context).info),
            ),
          ),
        );
    } finally {
      if (mounted) safeSetState(() => _reenviando = false);
    }
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => VerificaoPageModel());

    _model.textController ??= TextEditingController()
      ..addListener(() {
        debugLogWidgetClass(_model);
      });
    _model.textFieldFocusNode ??= FocusNode();
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);

    _model.dispose();

    super.dispose();
  }

  @override
  void didUpdateWidget(VerificaoPageWidget oldWidget) {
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

    return /*ff:Scaffold_dgvnhmjr*/ GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
        appBar: /*ff:AppBar_k2txubhl*/ AppBar(
          backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
          automaticallyImplyLeading: false,
          leading: /*ff:IconButton_vb4lbkkc*/ FlutterFlowIconButton(
            borderRadius: 12.0,
            buttonSize: 44.0,
            icon: Icon(
              Icons.arrow_back_rounded,
              color: FlutterFlowTheme.of(context).primary,
              size: 24.0,
            ),
            onPressed: () async {
              if (Navigator.of(context).canPop()) {
                context.pop();
              } else {
                context.goNamed(LoginPageWidget.routeName);
              }
            },
          ),
          title: /*ff:Text_of8ws189*/ Text(
            'Verificação',
            style: FlutterFlowTheme.of(context).headlineSmall.override(
                  font: GoogleFonts.acme(
                    fontWeight:
                        FlutterFlowTheme.of(context).headlineSmall.fontWeight,
                    fontStyle:
                        FlutterFlowTheme.of(context).headlineSmall.fontStyle,
                  ),
                  color: FlutterFlowTheme.of(context).primary,
                  letterSpacing: 0.0,
                  fontWeight:
                      FlutterFlowTheme.of(context).headlineSmall.fontWeight,
                  fontStyle:
                      FlutterFlowTheme.of(context).headlineSmall.fontStyle,
                ),
          ),
          actions: [],
          centerTitle: true,
          elevation: 0.0,
        ),
        body: SafeArea(
          top: true,
          child: /*ff:Column_ajso33tg*/ Padding(
            padding: EdgeInsetsDirectional.fromSTEB(24.0, 20.0, 24.0, 20.0),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.max,
                crossAxisAlignment: (FFCrossAxisAlignment.center).flutterValue,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  /*ff:Container_o6f0i2od*/ Container(
                    width: 72.0,
                    height: 72.0,
                    decoration: BoxDecoration(
                      color: FlutterFlowTheme.of(context).creamSurface,
                      borderRadius: BorderRadius.circular(36.0),
                      border: Border.all(
                        color: FlutterFlowTheme.of(context).alternate,
                        width: 1.0,
                      ),
                    ),
                    alignment: AlignmentDirectional(0.0, 0.0),
                    child: /*ff:Icon_lyhf7s1m*/ Icon(
                      Icons.mark_email_read_outlined,
                      color: FlutterFlowTheme.of(context).primary,
                      size: 34.0,
                    ),
                  ),
                  /*ff:Column_c3uy8g0l*/ Column(
                    mainAxisSize: MainAxisSize.max,
                    mainAxisAlignment: (FFMainAxisAlignment.start).flutterValue,
                    crossAxisAlignment:
                        (FFCrossAxisAlignment.center).flutterValue,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      /*ff:Text_zmaflg0n*/ Text(
                        'Confirme seu e-mail',
                        textAlign: TextAlign.center,
                        style: FlutterFlowTheme.of(context)
                            .headlineMedium
                            .override(
                              font: GoogleFonts.acme(
                                fontWeight: FlutterFlowTheme.of(context)
                                    .headlineMedium
                                    .fontWeight,
                                fontStyle: FlutterFlowTheme.of(context)
                                    .headlineMedium
                                    .fontStyle,
                              ),
                              color: FlutterFlowTheme.of(context).primary,
                              letterSpacing: 0.0,
                              fontWeight: FlutterFlowTheme.of(context)
                                  .headlineMedium
                                  .fontWeight,
                              fontStyle: FlutterFlowTheme.of(context)
                                  .headlineMedium
                                  .fontStyle,
                            ),
                      ),
                      /*ff:Text_llwadfrq*/ Text(
                        'Código de verificação enviado para o seu e-mail:',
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
                              color: FlutterFlowTheme.of(context).secondary,
                              letterSpacing: 0.0,
                              fontWeight: FlutterFlowTheme.of(context)
                                  .bodyMedium
                                  .fontWeight,
                              fontStyle: FlutterFlowTheme.of(context)
                                  .bodyMedium
                                  .fontStyle,
                            ),
                      ),
                      /*ff:Text_6s24dk6w*/ Text(
                        widget!.email!,
                        textAlign: TextAlign.center,
                        style: FlutterFlowTheme.of(context).titleSmall.override(
                              font: GoogleFonts.inter(
                                fontWeight: FlutterFlowTheme.of(context)
                                    .titleSmall
                                    .fontWeight,
                                fontStyle: FlutterFlowTheme.of(context)
                                    .titleSmall
                                    .fontStyle,
                              ),
                              color: FlutterFlowTheme.of(context).primary,
                              letterSpacing: 0.0,
                              fontWeight: FlutterFlowTheme.of(context)
                                  .titleSmall
                                  .fontWeight,
                              fontStyle: FlutterFlowTheme.of(context)
                                  .titleSmall
                                  .fontStyle,
                            ),
                      ),
                    ].divide(SizedBox(height: 6.0)),
                  ),
                  /*ff:Container_8b8cwvax*/ Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: FlutterFlowTheme.of(context).secondaryBackground,
                      boxShadow: [
                        BoxShadow(
                          blurRadius: 8.0,
                          color: Color(0x0D000000),
                          offset: Offset(
                            0.0,
                            3.0,
                          ),
                        )
                      ],
                      borderRadius: BorderRadius.circular(16.0),
                      border: Border.all(
                        color: FlutterFlowTheme.of(context).alternate,
                        width: 1.0,
                      ),
                    ),
                    child: /*ff:Column_p8c4lic2*/ Padding(
                      padding: EdgeInsets.all(20.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.max,
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          /*ff:TextField_8xo5kwyg*/ Container(
                            width: double.infinity,
                            child: TextFormField(
                              controller: _model.textController,
                              focusNode: _model.textFieldFocusNode,
                              autofocus: false,
                              enabled: true,
                              obscureText: false,
                              decoration: InputDecoration(
                                isDense: true,
                                labelText: 'Código de verificação',
                                labelStyle: FlutterFlowTheme.of(context)
                                    .labelMedium
                                    .override(
                                      font: GoogleFonts.inter(
                                        fontWeight: FlutterFlowTheme.of(context)
                                            .labelMedium
                                            .fontWeight,
                                        fontStyle: FlutterFlowTheme.of(context)
                                            .labelMedium
                                            .fontStyle,
                                      ),
                                      color:
                                          FlutterFlowTheme.of(context).primary,
                                      letterSpacing: 0.0,
                                      fontWeight: FlutterFlowTheme.of(context)
                                          .labelMedium
                                          .fontWeight,
                                      fontStyle: FlutterFlowTheme.of(context)
                                          .labelMedium
                                          .fontStyle,
                                    ),
                                hintText: 'Digite o código numérico',
                                hintStyle: FlutterFlowTheme.of(context)
                                    .bodyMedium
                                    .override(
                                      font: GoogleFonts.inter(
                                        fontWeight: FlutterFlowTheme.of(context)
                                            .bodyMedium
                                            .fontWeight,
                                        fontStyle: FlutterFlowTheme.of(context)
                                            .bodyMedium
                                            .fontStyle,
                                      ),
                                      color: FlutterFlowTheme.of(context)
                                          .secondaryText,
                                      letterSpacing: 0.0,
                                      fontWeight: FlutterFlowTheme.of(context)
                                          .bodyMedium
                                          .fontWeight,
                                      fontStyle: FlutterFlowTheme.of(context)
                                          .bodyMedium
                                          .fontStyle,
                                    ),
                                enabledBorder: OutlineInputBorder(
                                  borderSide: BorderSide(
                                    color:
                                        FlutterFlowTheme.of(context).alternate,
                                    width: 1.0,
                                  ),
                                  borderRadius: BorderRadius.circular(12.0),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderSide: BorderSide(
                                    color: FlutterFlowTheme.of(context).primary,
                                    width: 1.0,
                                  ),
                                  borderRadius: BorderRadius.circular(12.0),
                                ),
                                errorBorder: OutlineInputBorder(
                                  borderSide: BorderSide(
                                    color: FlutterFlowTheme.of(context).error,
                                    width: 1.0,
                                  ),
                                  borderRadius: BorderRadius.circular(12.0),
                                ),
                                focusedErrorBorder: OutlineInputBorder(
                                  borderSide: BorderSide(
                                    color: FlutterFlowTheme.of(context).error,
                                    width: 1.0,
                                  ),
                                  borderRadius: BorderRadius.circular(12.0),
                                ),
                                filled: true,
                                fillColor:
                                    FlutterFlowTheme.of(context).creamSurface,
                                contentPadding: EdgeInsetsDirectional.fromSTEB(
                                    16.0, 16.0, 16.0, 16.0),
                                prefixIcon: Icon(
                                  Icons.pin_outlined,
                                  color: FlutterFlowTheme.of(context).primary,
                                ),
                              ),
                              style: FlutterFlowTheme.of(context)
                                  .headlineSmall
                                  .override(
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
                              textAlign: TextAlign.center,
                              keyboardType: TextInputType.number,
                              maxLength: 6,
                              buildCounter: (_, {required currentLength, required isFocused, required maxLength}) =>
                                  null,
                              onChanged: (_) {
                                if (_mensagemErro != null) {
                                  safeSetState(() => _mensagemErro = null);
                                }
                              },
                              cursorColor: FlutterFlowTheme.of(context).primary,
                              enableInteractiveSelection: true,
                              validator: _model.textControllerValidator
                                  .asValidator(context),
                            ),
                          ),
                          if (_mensagemErro != null &&
                              _mensagemErro!.isNotEmpty)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14.0,
                                vertical: 11.0,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFEF2F2),
                                borderRadius: BorderRadius.circular(12.0),
                                border: Border.all(
                                  color: const Color(0xFFFECACA),
                                  width: 1.0,
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Padding(
                                    padding: EdgeInsets.only(top: 1.0),
                                    child: Icon(
                                      Icons.error_outline_rounded,
                                      color: Color(0xFFD9381E),
                                      size: 18.0,
                                    ),
                                  ),
                                  const SizedBox(width: 8.0),
                                  Expanded(
                                    child: Text(
                                      _mensagemErro!,
                                      style: GoogleFonts.inter(
                                        color: const Color(0xFFB91C1C),
                                        fontSize: 13.0,
                                        fontWeight: FontWeight.w600,
                                        height: 1.35,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          /*ff:Button_qgzhnthu*/ FFButtonWidget(
                            onPressed: _verificando ? null : _confirmarCodigo,
                            text: _verificando ? 'Verificando...' : 'Verificar',
                            options: FFButtonOptions(
                              width: double.infinity,
                              height: 50.0,
                              padding: EdgeInsetsDirectional.fromSTEB(
                                  0.0, 0.0, 0.0, 0.0),
                              iconPadding: EdgeInsets.all(0.0),
                              color: FlutterFlowTheme.of(context).primary,
                              textStyle: FlutterFlowTheme.of(context)
                                  .titleMedium
                                  .override(
                                    font: GoogleFonts.inter(
                                      fontWeight: FlutterFlowTheme.of(context)
                                          .titleMedium
                                          .fontWeight,
                                      fontStyle: FlutterFlowTheme.of(context)
                                          .titleMedium
                                          .fontStyle,
                                    ),
                                    color: FlutterFlowTheme.of(context).info,
                                    letterSpacing: 0.0,
                                    fontWeight: FlutterFlowTheme.of(context)
                                        .titleMedium
                                        .fontWeight,
                                    fontStyle: FlutterFlowTheme.of(context)
                                        .titleMedium
                                        .fontStyle,
                                  ),
                              elevation: 2.0,
                              borderRadius: BorderRadius.circular(12.0),
                            ),
                          ),
                          Center(
                            child: TextButton(
                              onPressed: (_reenviando || _verificando)
                                  ? null
                                  : _reenviarCodigo,
                              style: TextButton.styleFrom(
                                minimumSize: const Size(44, 44),
                              ),
                              child: Text(
                                _reenviando
                                    ? 'Reenviando...'
                                    : 'Reenviar código',
                                style: GoogleFonts.inter(
                                  color: FlutterFlowTheme.of(context).secondary,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ].divide(SizedBox(height: 16.0)),
                      ),
                    ),
                  ),
                ].divide(SizedBox(height: 16.0)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
