import '/auth/brevo_otp_service.dart';
import '/auth/custom_auth/auth_util.dart';
import '/services/perfil_usuario_service.dart';
import '/backend/api_requests/api_calls.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/custom_code/actions/index.dart' as actions;
import '/custom_code/widgets/index.dart' as custom_widgets;
import '/index.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'login_page_model.dart';
export 'login_page_model.dart';

class LoginPageWidget extends StatefulWidget {
  const LoginPageWidget({super.key});

  static String routeName = 'LoginPage';
  static String routePath = '/loginPage';

  @override
  State<LoginPageWidget> createState() => _LoginPageWidgetState();
}

class _LoginPageWidgetState extends State<LoginPageWidget>
    with RouteAware, SingleTickerProviderStateMixin {
  static const Color _verde = Color(0xFF1B3B1A);
  static const Color _verdeHeaderFim = Color(0xFF2C5E2A);
  static const Color _verdeBotaoFim = Color(0xFF2E632B);
  static const Color _verdeSucesso = Color(0xFF1F7A3A);
  static const Color _dourado = Color(0xFFE89B25);
  static const Color _campoFundo = Color(0xFFF3F4F6);
  static const Color _borda = Color(0xFFE5E7EB);
  static const Color _texto = Color(0xFF111827);
  static const Color _textoSuave = Color(0xFF6B7280);
  static const Color _iconeOlho = Color(0xFF4B5563);
  static const Color _erro = Color(0xFFD9381E);

  static const int _duracaoTotalMs = 1080;

  late LoginPageModel _model;
  final scaffoldKey = GlobalKey<ScaffoldState>();

  late final AnimationController _entryController;
  late final Animation<double> _headerFade;
  late final Animation<Offset> _headerSlide;

  bool _manterConectado = true;
  bool _entrando = false;
  bool _entrandoGoogle = false;
  String _emailRecuperacaoAtual = '';

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => LoginPageModel());
    _manterConectado = authManager.manterConectado;

    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: _duracaoTotalMs),
    );
    _headerFade = CurvedAnimation(
      parent: _entryController,
      curve: const Interval(0.0, 0.42, curve: Curves.easeOutCubic),
    );
    _headerSlide = Tween<Offset>(
      begin: const Offset(0, -0.22),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entryController,
        curve: const Interval(0.0, 0.42, curve: Curves.easeOutCubic),
      ),
    );

    _model.emailTextController ??= TextEditingController()
      ..addListener(() {
        debugLogWidgetClass(_model);
      });
    _model.emailFocusNode ??= FocusNode();

    _model.senhaTextController ??= TextEditingController()
      ..addListener(() {
        debugLogWidgetClass(_model);
      });
    _model.senhaFocusNode ??= FocusNode();
    _model.senhaFocusNode!.addListener(() => safeSetState(() {}));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _entryController.forward();
      }
    });
  }

  @override
  void dispose() {
    _entryController.dispose();
    routeObserver.unsubscribe(this);
    _model.dispose();
    super.dispose();
  }

  Widget _animarBloco(int ordem, Widget child) {
    final inicio = ((140 + (ordem * 80)) / _duracaoTotalMs).clamp(0.0, 0.85);
    final fim = ((140 + (ordem * 80) + 340) / _duracaoTotalMs).clamp(0.1, 1.0);
    final anim = CurvedAnimation(
      parent: _entryController,
      curve: Interval(inicio, fim, curve: Curves.easeOutCubic),
    );
    return AnimatedBuilder(
      animation: anim,
      child: child,
      builder: (context, child) {
        final v = anim.value;
        return Opacity(
          opacity: v.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, 18.0 * (1.0 - v)),
            child: child,
          ),
        );
      },
    );
  }

  @override
  void didUpdateWidget(LoginPageWidget oldWidget) {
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

  void _mostrarAviso(String mensagem, {bool info = false, bool sucesso = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor:
              sucesso ? _verdeSucesso : (info ? _verde : _erro),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          duration: const Duration(milliseconds: 3500),
          content: Text(
            mensagem,
            style: GoogleFonts.inter(
              color: Colors.white,
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
  }

  String _extrairMensagemErroLogin(ApiCallResponse? resp) {
    final body = resp?.jsonBody;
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
    final rawTxt = (resp?.bodyText ?? '').trim();
    if (rawTxt.isNotEmpty && !rawTxt.startsWith('<')) {
      try {
        final dec = jsonDecode(rawTxt);
        if (dec is Map) {
          final msg = (dec['message'] ?? dec['payload'] ?? '').toString().trim();
          if (msg.isNotEmpty && msg.toLowerCase() != 'null') return msg;
        }
      } catch (_) {
        if (rawTxt.length <= 180) return rawTxt;
      }
    }
    return 'Não foi possível entrar. Confira seus dados e tente novamente.';
  }

  Future<void> _fazerLogin() async {
    if (_entrando) return;
    FocusScope.of(context).unfocus();
    final email = _model.emailTextController.text.trim().toLowerCase();
    final senha = _model.senhaTextController.text;

    if (email.isEmpty || senha.isEmpty) {
      _mostrarAviso('Preencha seu e-mail e senha para entrar.');
      return;
    }

    HapticFeedback.lightImpact();
    safeSetState(() => _entrando = true);

    try {
      await authManager.definirManterConectado(_manterConectado);
      _model.respostaLogin = await AutenticarUsuarioCall.call(
        email: email,
        password: senha,
      );

      if (_model.respostaLogin?.succeeded ?? false) {
        final loginJson = _model.respostaLogin?.jsonBody;
        final authTokenRaw = (getJsonField(
                  (loginJson ?? ''),
                  r'''$.authToken''',
                ) ??
                getJsonField(
                  (loginJson ?? ''),
                  r'''$.token''',
                ) ??
                '')
            .toString()
            .trim();
        final authToken =
            authTokenRaw.toLowerCase() == 'null' ? '' : authTokenRaw;
        final idLogin = PerfilUsuarioService.extrairUserIdDePayload(loginJson);
        String authUid = idLogin != null ? idLogin.toString() : '';
        final nomeApi = PerfilUsuarioService.extrairNomeDePayload(loginJson);
        final emailApi = PerfilUsuarioService.extrairEmailDePayload(loginJson);
        final telApi = PerfilUsuarioService.extrairTelefoneDePayload(loginJson);
        final emailFinal = emailApi.isNotEmpty ? emailApi : email;

        if (!mounted) return;
        GoRouter.of(context).prepareAuthEvent();
        await authManager.signIn(
          authenticationToken: authToken,
          authUid: authUid,
        );
        if (!mounted) return;
        await actions.salvarDadosUsuarioAppState(
          context,
          nomeApi,
          emailFinal,
          telApi,
        );
        await PerfilUsuarioService.persistirDadosUsuarioLocal(
          userId: idLogin,
          nome: nomeApi,
          email: emailFinal,
          telefone: telApi,
        );
        // Se o login retornou apenas authToken (ou sem nome/id/telefone),
        // busca imediatamente GET /auth/me com o Bearer token recém-recebido.
        Map<String, dynamic>? mePayload;
        if (nomeApi.isEmpty || idLogin == null || telApi.isEmpty) {
          mePayload = await PerfilUsuarioService.sincronizarPerfilXano(
            forcar: true,
            tokenOverride: authToken,
          );
          if (authUid.isEmpty && FFAppState().usuarioId > 0) {
            authUid = FFAppState().usuarioId.toString();
            await authManager.signIn(
              authenticationToken: authToken,
              authUid: authUid,
            );
          }
        }
        final dadosEnderecoLogin = <String, dynamic>{
          if (loginJson is Map) ...Map<String, dynamic>.from(loginJson),
          if (mePayload != null && mePayload.isNotEmpty) 'usuario': mePayload,
        };
        await actions.sincronizarEnderecoUsuario(
          tokenOverride: authToken,
          forcar: true,
          dadosLogin: dadosEnderecoLogin,
        );
        if (!mounted) return;
        context.pushNamedAuth(
          HomePageWidget.routeName,
          context.mounted,
        );
      } else {
        _mostrarAviso(_extrairMensagemErroLogin(_model.respostaLogin));
      }
    } finally {
      if (mounted) safeSetState(() => _entrando = false);
    }
  }

  Future<void> _abrirBottomSheetRecuperarSenha(BuildContext context) async {
    final emailInicial = _model.emailTextController.text.trim();
    String emailOriginalDigitado = emailInicial;
    String emailRecuperacao = emailInicial.toLowerCase();
    _emailRecuperacaoAtual = emailRecuperacao;

    final emailCtrl = TextEditingController(
      text: emailRecuperacao,
    );
    final codigoCtrl = TextEditingController();
    final novaSenhaCtrl = TextEditingController();
    final confirmarSenhaCtrl = TextEditingController();

    // Etapas:
    // 0 = Informar e-mail e disparar código OTP (BrevoOtpService)
    // 1 = Digitar e validar código OTP de 6 dígitos
    // 2 = Definir nova senha e salvar no Xano (ResetPasswordCall)
    // 3 = Concluído
    int etapa = 0;
    bool carregando = false;
    bool reenviando = false;
    bool mostrarNova = false;
    bool mostrarConf = false;
    String? mensagemErro;
    String? mensagemSucessoInline;
    final emailRegex =
        RegExp(r'^[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$');

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (sheetCtx, setSheetState) {
            final viewInsets = MediaQuery.of(sheetCtx).viewInsets.bottom;
            final safeBottom = MediaQuery.of(sheetCtx).padding.bottom;

            final String tituloModal = etapa == 0
                ? 'Redefinir senha'
                : (etapa == 1
                    ? 'Verificar código'
                    : (etapa == 2 ? 'Criar nova senha' : 'Código validado!'));
            final String subtituloModal = etapa == 0
                ? 'Enviaremos um código de verificação para o seu e-mail.'
                : (etapa == 1
                    ? 'Digite o código enviado para $emailRecuperacao.'
                    : (etapa == 2
                        ? 'Defina sua nova senha para $emailRecuperacao.'
                        : 'Sua solicitação de nova senha foi registrada.'));

            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              padding: EdgeInsets.fromLTRB(
                24,
                12,
                24,
                viewInsets + safeBottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFD1D5DB),
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: etapa == 3
                                ? const Color(0xFFECFDF3)
                                : _verde.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Icon(
                            etapa == 3
                                ? Icons.check_circle_rounded
                                : (etapa == 1
                                    ? Icons.mark_email_read_outlined
                                    : Icons.lock_reset_rounded),
                            color: etapa == 3 ? _verdeSucesso : _verde,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tituloModal,
                                style: GoogleFonts.inter(
                                  color: _texto,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                subtituloModal,
                                style: GoogleFonts.inter(
                                  color: _textoSuave,
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(sheetCtx).pop(),
                          icon: const Icon(
                            Icons.close_rounded,
                            color: _iconeOlho,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    if (mensagemErro != null) ...[
                      Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF2F2),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFFFECACA),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.error_outline_rounded,
                              color: _erro,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                mensagemErro!,
                                style: GoogleFonts.inter(
                                  color: const Color(0xFF991B1B),
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    if (mensagemSucessoInline != null) ...[
                      Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFECFDF3),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _verdeSucesso.withValues(alpha: 0.30),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.check_circle_outline_rounded,
                              color: _verdeSucesso,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                mensagemSucessoInline!,
                                style: GoogleFonts.inter(
                                  color: _verde,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    if (etapa == 0) ...[
                      TextField(
                        controller: emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        autocorrect: false,
                        enableSuggestions: false,
                        textCapitalization: TextCapitalization.none,
                        textInputAction: TextInputAction.done,
                        style: GoogleFonts.inter(
                          color: _texto,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w500,
                        ),
                        cursorColor: _verde,
                        decoration: _decoracaoCampo(
                          hint: 'E-mail cadastrado',
                          prefixIcon: Icons.mail_outline_rounded,
                        ),
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        height: 52,
                        child: FilledButton(
                          onPressed: carregando
                              ? null
                              : () async {
                                  final emailDigitado = emailCtrl.text.trim();
                                  final emailNormalizado =
                                      emailDigitado.toLowerCase();
                                  if (!emailRegex.hasMatch(emailNormalizado)) {
                                    setSheetState(() {
                                      mensagemErro =
                                          'Digite um e-mail válido para continuar.';
                                      mensagemSucessoInline = null;
                                    });
                                    return;
                                  }
                                  emailOriginalDigitado = emailDigitado;
                                  emailRecuperacao = emailNormalizado;
                                  _emailRecuperacaoAtual = emailNormalizado;
                                  emailCtrl.text = emailNormalizado;

                                  HapticFeedback.lightImpact();
                                  setSheetState(() {
                                    carregando = true;
                                    mensagemErro = null;
                                    mensagemSucessoInline = null;
                                  });
                                  final erro = await BrevoOtpService.instance
                                      .sendCode(
                                    emailRecuperacao,
                                    ehRedefinicaoSenha: true,
                                  );
                                  if (!sheetCtx.mounted) return;
                                  if (erro != null) {
                                    setSheetState(() {
                                      carregando = false;
                                      mensagemErro = erro;
                                    });
                                    return;
                                  }
                                  setSheetState(() {
                                    carregando = false;
                                    etapa = 1;
                                    mensagemSucessoInline =
                                        'Código enviado! Confira sua caixa de entrada e spam.';
                                  });
                                },
                          style: FilledButton.styleFrom(
                            backgroundColor: _verde,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(28),
                            ),
                          ),
                          child: carregando
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.3,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  'Enviar código',
                                  style: GoogleFonts.inter(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                        ),
                      ),
                    ] else if (etapa == 1) ...[
                      TextField(
                        controller: codigoCtrl,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.done,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(6),
                        ],
                        style: GoogleFonts.inter(
                          color: _texto,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 3.0,
                        ),
                        cursorColor: _verde,
                        decoration: _decoracaoCampo(
                          hint: 'Código de 6 dígitos',
                          prefixIcon: Icons.pin_outlined,
                        ),
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        height: 52,
                        child: FilledButton(
                          onPressed: carregando
                              ? null
                              : () async {
                                  final codigoLimpo = codigoCtrl.text
                                      .replaceAll(RegExp(r'\D'), '')
                                      .trim();
                                  if (codigoLimpo.length != 6) {
                                    setSheetState(() {
                                      mensagemErro =
                                          'Digite o código de 6 dígitos recebido no seu e-mail.';
                                      mensagemSucessoInline = null;
                                    });
                                    return;
                                  }
                                  HapticFeedback.lightImpact();
                                  final valido = BrevoOtpService.instance
                                      .verifyCode(
                                    emailRecuperacao,
                                    codigoLimpo,
                                  );
                                  if (!valido) {
                                    setSheetState(() {
                                      mensagemErro =
                                          'Código inválido ou expirado. Verifique os 6 dígitos e tente novamente.';
                                      mensagemSucessoInline = null;
                                    });
                                    return;
                                  }
                                  setSheetState(() {
                                    mensagemErro = null;
                                    etapa = 2;
                                    mensagemSucessoInline =
                                        'Código validado! Agora crie sua nova senha.';
                                  });
                                },
                          style: FilledButton.styleFrom(
                            backgroundColor: _verde,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(28),
                            ),
                          ),
                          child: carregando
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.3,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  'Verificar código',
                                  style: GoogleFonts.inter(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Center(
                        child: TextButton(
                          onPressed: reenviando
                              ? null
                              : () async {
                                  HapticFeedback.selectionClick();
                                  setSheetState(() {
                                    reenviando = true;
                                    mensagemErro = null;
                                    mensagemSucessoInline = null;
                                  });
                                  final erro = await BrevoOtpService.instance
                                      .sendCode(
                                    emailRecuperacao,
                                    ehRedefinicaoSenha: true,
                                  );
                                  if (!sheetCtx.mounted) return;
                                  setSheetState(() {
                                    reenviando = false;
                                    if (erro != null) {
                                      mensagemErro = erro;
                                    } else {
                                      mensagemSucessoInline =
                                          'Novo código enviado para $emailRecuperacao.';
                                    }
                                  });
                                },
                          child: Text(
                            reenviando ? 'Reenviando...' : 'Reenviar código',
                            style: GoogleFonts.inter(
                              color: _verde,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ] else if (etapa == 2) ...[
                      TextField(
                        controller: novaSenhaCtrl,
                        obscureText: !mostrarNova,
                        textInputAction: TextInputAction.next,
                        style: GoogleFonts.inter(
                          color: _texto,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w500,
                        ),
                        cursorColor: _verde,
                        decoration: _decoracaoCampo(
                          hint: 'Nova senha (mín. 6 caracteres)',
                          prefixIcon: Icons.lock_outline_rounded,
                          suffixIcon: IconButton(
                            onPressed: () => setSheetState(
                              () => mostrarNova = !mostrarNova,
                            ),
                            icon: Icon(
                              mostrarNova
                                  ? Icons.visibility_rounded
                                  : Icons.visibility_off_rounded,
                              color: _iconeOlho,
                              size: 21,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: confirmarSenhaCtrl,
                        obscureText: !mostrarConf,
                        textInputAction: TextInputAction.done,
                        style: GoogleFonts.inter(
                          color: _texto,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w500,
                        ),
                        cursorColor: _verde,
                        decoration: _decoracaoCampo(
                          hint: 'Confirmar nova senha',
                          prefixIcon: Icons.lock_outline_rounded,
                          suffixIcon: IconButton(
                            onPressed: () => setSheetState(
                              () => mostrarConf = !mostrarConf,
                            ),
                            icon: Icon(
                              mostrarConf
                                  ? Icons.visibility_rounded
                                  : Icons.visibility_off_rounded,
                              color: _iconeOlho,
                              size: 21,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        height: 52,
                        child: FilledButton(
                          onPressed: carregando
                              ? null
                              : () async {
                                  final nova = novaSenhaCtrl.text.trim();
                                  final conf = confirmarSenhaCtrl.text.trim();
                                  if (nova.length < 6) {
                                    setSheetState(() {
                                      mensagemErro =
                                          'A nova senha deve ter pelo menos 6 caracteres.';
                                      mensagemSucessoInline = null;
                                    });
                                    return;
                                  }
                                  if (nova != conf) {
                                    setSheetState(() {
                                      mensagemErro =
                                          'As senhas digitadas não coincidem.';
                                      mensagemSucessoInline = null;
                                    });
                                    return;
                                  }
                                  HapticFeedback.lightImpact();
                                  setSheetState(() {
                                    carregando = true;
                                    mensagemErro = null;
                                    mensagemSucessoInline = null;
                                  });

                                  final emailAlvo = (emailRecuperacao.isNotEmpty
                                          ? emailRecuperacao
                                          : (_emailRecuperacaoAtual.isNotEmpty
                                              ? _emailRecuperacaoAtual
                                              : emailCtrl.text.trim()))
                                      .trim()
                                      .toLowerCase();
                                  if (emailAlvo.isEmpty) {
                                    setSheetState(() {
                                      carregando = false;
                                      mensagemErro =
                                          'E-mail não identificado. Feche e reinicie a redefinição de senha.';
                                      mensagemSucessoInline = null;
                                    });
                                    return;
                                  }

                                  bool respostaNulaOuVazia(ApiCallResponse r) {
                                    final raw = r.bodyText.trim();
                                    return raw.isEmpty ||
                                        raw.toLowerCase() == 'null' ||
                                        r.jsonBody == null ||
                                        (r.jsonBody is String &&
                                            r.jsonBody
                                                .toString()
                                                .trim()
                                                .isEmpty) ||
                                        (r.jsonBody is Map &&
                                            (r.jsonBody as Map).isEmpty);
                                  }

                                  try {
                                    var resp = await ResetPasswordCall.call(
                                      email: emailAlvo,
                                      newPassword: nova,
                                    );
                                    if (!sheetCtx.mounted) return;

                                    // Fallback caso a conta tenha sido gravada com maiúsculas/minúsculas originais no Xano
                                    if (resp.statusCode == 200 &&
                                        resp.succeeded &&
                                        respostaNulaOuVazia(resp) &&
                                        emailOriginalDigitado.isNotEmpty &&
                                        emailOriginalDigitado != emailAlvo) {
                                      resp = await ResetPasswordCall.call(
                                        email: emailOriginalDigitado,
                                        newPassword: nova,
                                      );
                                      if (!sheetCtx.mounted) return;
                                    }

                                    if (resp.statusCode == 200 &&
                                        resp.succeeded) {
                                      if (respostaNulaOuVazia(resp)) {
                                        setSheetState(() {
                                          carregando = false;
                                          mensagemErro =
                                              'Nenhuma conta encontrada com o e-mail "$emailAlvo".';
                                          mensagemSucessoInline = null;
                                        });
                                        return;
                                      }
                                      _model.emailTextController?.text =
                                          emailAlvo;
                                      _model.senhaTextController?.clear();
                                      Navigator.of(sheetCtx).pop();
                                      _mostrarAviso(
                                        'Senha redefinida com sucesso! Faça login com sua nova senha.',
                                        sucesso: true,
                                      );
                                      return;
                                    }

                                    String erroMsg =
                                        'Não foi possível salvar a nova senha agora (HTTP ${resp.statusCode}). Tente novamente.';
                                    final body = resp.jsonBody;
                                    if (resp.statusCode == 404) {
                                      erroMsg =
                                          'Serviço de redefinição de senha indisponível no momento (HTTP 404). Tente novamente.';
                                    } else if (body is Map) {
                                      final msg = (body['message'] ??
                                              body['mensagem'] ??
                                              body['error'] ??
                                              '')
                                          .toString()
                                          .trim();
                                      if (msg.isNotEmpty) {
                                        erroMsg = msg;
                                      }
                                    }
                                    setSheetState(() {
                                      carregando = false;
                                      mensagemErro = erroMsg;
                                    });
                                  } catch (_) {
                                    if (!sheetCtx.mounted) return;
                                    setSheetState(() {
                                      carregando = false;
                                      mensagemErro =
                                          'Sem conexão no momento. Tente novamente em instantes.';
                                    });
                                  }
                                },
                          style: FilledButton.styleFrom(
                            backgroundColor: _verde,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(28),
                            ),
                          ),
                          child: carregando
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.3,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  'Redefinir senha',
                                  style: GoogleFonts.inter(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                        ),
                      ),
                    ] else ...[
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFECFDF3),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: _verdeSucesso.withValues(alpha: 0.30),
                          ),
                        ),
                        child: Text(
                          'Código validado com sucesso para ${emailCtrl.text.trim()}! Assim que o endpoint de gravação da nova senha for habilitado no Xano, a troca será aplicada automaticamente.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.inter(
                            color: _verde,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            height: 1.42,
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        height: 52,
                        child: FilledButton(
                          onPressed: () {
                            _model.emailTextController?.text = emailRecuperacao;
                            Navigator.of(sheetCtx).pop();
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: _verde,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(28),
                            ),
                          ),
                          child: Text(
                            'Voltar para o login',
                            style: GoogleFonts.inter(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    emailCtrl.dispose();
    codigoCtrl.dispose();
    novaSenhaCtrl.dispose();
    confirmarSenhaCtrl.dispose();
  }

  InputDecoration _decoracaoCampo({
    required String hint,
    required IconData prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.inter(
        color: const Color(0xFF9CA3AF),
        fontSize: 15,
        fontWeight: FontWeight.w400,
      ),
      prefixIcon: Padding(
        padding: const EdgeInsets.only(left: 16, right: 12),
        child: Icon(
          prefixIcon,
          color: _textoSuave,
          size: 20,
        ),
      ),
      prefixIconConstraints: const BoxConstraints(
        minWidth: 48,
        minHeight: 54,
      ),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: _campoFundo,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 17,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.transparent, width: 1.0),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: _verde, width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: _erro, width: 1.2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: _erro, width: 1.6),
      ),
    );
  }

  Future<void> _fazerLoginGoogle() async {
    if (_entrandoGoogle || _entrando) return;
    FocusScope.of(context).unfocus();
    HapticFeedback.lightImpact();
    safeSetState(() => _entrandoGoogle = true);

    try {
      await authManager.definirManterConectado(_manterConectado);
      if (!mounted) return;
      final user = await authManager.signInWithGoogle(context);
      if (!mounted) return;
      if (user == null) {
        // Usuário cancelou/fechou o popup do Google: encerra silenciosamente
        return;
      }
      await actions.sincronizarEnderecoUsuario(forcar: false);
      if (!mounted) return;
      context.pushNamedAuth(
        HomePageWidget.routeName,
        context.mounted,
      );
    } catch (_) {
      if (mounted) {
        _mostrarAviso(
          'Não foi possível entrar com o Google agora. Tente novamente.',
        );
      }
    } finally {
      if (mounted) safeSetState(() => _entrandoGoogle = false);
    }
  }

  Widget _botaoContinuarComGoogle() {
    return Material(
      color: _campoFundo,
      borderRadius: BorderRadius.circular(28),
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: (_entrandoGoogle || _entrando) ? null : _fazerLoginGoogle,
        child: Container(
          width: double.infinity,
          height: 52,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: _borda, width: 1.0),
          ),
          alignment: Alignment.center,
          child: _entrandoGoogle
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.3,
                    color: _verde,
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(
                      width: 22,
                      height: 22,
                      child: CustomPaint(
                        painter: _GoogleLogoColoridoPainter(),
                      ),
                    ),
                    const SizedBox(width: 11),
                    Text(
                      'Continuar com Google',
                      style: GoogleFonts.inter(
                        color: _texto,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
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
    DebugFlutterFlowModelContext.maybeOf(context)
        ?.parentModelCallback
        ?.call(_model);
    debugLogWidgetClass(_model);

    final topInset = MediaQuery.paddingOf(context).top;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final podeVoltar = Navigator.of(context).canPop();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
          FocusManager.instance.primaryFocus?.unfocus();
        },
        child: Scaffold(
          key: scaffoldKey,
          backgroundColor: Colors.white,
          body: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Cabeçalho curvo em degradê verde (#1B3B1A -> #2C5E2A) com entrada fluida de cima para baixo
                FadeTransition(
                  opacity: _headerFade,
                  child: SlideTransition(
                    position: _headerSlide,
                    child: Container(
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [_verde, _verdeHeaderFim],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.vertical(
                          bottom: Radius.circular(32),
                        ),
                      ),
                      padding: EdgeInsets.fromLTRB(
                        22,
                        topInset + (podeVoltar ? 8 : 22),
                        14,
                        26,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (podeVoltar) ...[
                            Material(
                              color: Colors.white.withValues(alpha: 0.14),
                              shape: const CircleBorder(),
                              child: InkWell(
                                customBorder: const CircleBorder(),
                                onTap: () {
                                  HapticFeedback.lightImpact();
                                  context.pop();
                                },
                                child: const SizedBox(
                                  width: 40,
                                  height: 40,
                                  child: Icon(
                                    Icons.arrow_back_ios_new_rounded,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                          ],
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    RichText(
                                      text: TextSpan(
                                        style: GoogleFonts.inter(
                                          fontSize: 28,
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: -0.7,
                                          height: 1.08,
                                        ),
                                        children: const [
                                          TextSpan(
                                            text: 'Sabor\n',
                                            style:
                                                TextStyle(color: Colors.white),
                                          ),
                                          TextSpan(
                                            text: 'Local',
                                            style:
                                                TextStyle(color: Colors.white),
                                          ),
                                          TextSpan(
                                            text: '.',
                                            style: TextStyle(color: _dourado),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      'Comida mineira artesanal,\nquentinha na sua porta.',
                                      style: GoogleFonts.inter(
                                        color: Colors.white
                                            .withValues(alpha: 0.84),
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w500,
                                        height: 1.38,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 6),
                              const custom_widgets.MotoSaborMineiroIllustration(
                                width: 146,
                                height: 118,
                                sobreFundoEscuro: true,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Área inferior em branco puro (#FFFFFF) com cascata suave
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    24,
                    30,
                    24,
                    bottomInset + 24,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _animarBloco(
                        0,
                        Text(
                          'Bem-vindo de volta',
                          style: GoogleFonts.inter(
                            color: _texto,
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                            height: 1.15,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Campo E-mail (altura 54px, #F3F4F6, radius 16)
                      _animarBloco(
                        1,
                        SizedBox(
                          height: 54,
                          child: TextFormField(
                            controller: _model.emailTextController,
                            focusNode: _model.emailFocusNode,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.email],
                            style: GoogleFonts.inter(
                              color: _texto,
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                            ),
                            cursorColor: _verde,
                            decoration: _decoracaoCampo(
                              hint: 'E-mail',
                              prefixIcon: Icons.mail_outline_rounded,
                            ),
                            validator: _model.emailTextControllerValidator
                                .asValidator(context),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Campo Senha (altura 54px, #F3F4F6, radius 16, olho #4B5563)
                      _animarBloco(
                        2,
                        SizedBox(
                          height: 54,
                          child: TextFormField(
                            controller: _model.senhaTextController,
                            focusNode: _model.senhaFocusNode,
                            obscureText: !_model.senhaVisibility,
                            textInputAction: TextInputAction.done,
                            autofillHints: const [AutofillHints.password],
                            onFieldSubmitted: (_) => _fazerLogin(),
                            style: GoogleFonts.inter(
                              color: _texto,
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                            ),
                            cursorColor: _verde,
                            decoration: _decoracaoCampo(
                              hint: 'Senha',
                              prefixIcon: Icons.lock_outline_rounded,
                              suffixIcon: IconButton(
                                focusNode:
                                    _model.senhaPasswordVisibilityFocusNode,
                                tooltip: _model.senhaVisibility
                                    ? 'Ocultar senha'
                                    : 'Mostrar senha',
                                onPressed: () => safeSetState(
                                  () => _model.senhaVisibility =
                                      !_model.senhaVisibility,
                                ),
                                icon: Icon(
                                  _model.senhaVisibility
                                      ? Icons.visibility_rounded
                                      : Icons.visibility_off_rounded,
                                  color: _iconeOlho,
                                  size: 22,
                                ),
                              ),
                            ),
                            validator: _model.senhaTextControllerValidator
                                .asValidator(context),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Linha de opções: Manter conectado + Esqueceu a senha?
                      _animarBloco(
                        3,
                        Row(
                          children: [
                            InkWell(
                              borderRadius: BorderRadius.circular(8),
                              onTap: () {
                                HapticFeedback.selectionClick();
                                final novoValor = !_manterConectado;
                                setState(() => _manterConectado = novoValor);
                                authManager.definirManterConectado(novoValor);
                              },
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 4),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 160),
                                      width: 21,
                                      height: 21,
                                      decoration: BoxDecoration(
                                        color: _manterConectado
                                            ? _verde
                                            : Colors.transparent,
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(
                                          color: _manterConectado
                                              ? _verde
                                              : const Color(0xFFD1D5DB),
                                          width: 1.6,
                                        ),
                                      ),
                                      child: _manterConectado
                                          ? const Icon(
                                              Icons.check_rounded,
                                              color: Colors.white,
                                              size: 15,
                                            )
                                          : null,
                                    ),
                                    const SizedBox(width: 9),
                                    Text(
                                      'Manter conectado',
                                      style: GoogleFonts.inter(
                                        color: _texto,
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const Spacer(),
                            TextButton(
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                  vertical: 6,
                                ),
                                minimumSize: const Size(44, 36),
                              ),
                              onPressed: () {
                                HapticFeedback.selectionClick();
                                _abrirBottomSheetRecuperarSenha(context);
                              },
                              child: Text(
                                'Esqueceu a senha?',
                                style: GoogleFonts.inter(
                                  color: _verde,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),

                      // Botão principal largo em pílula (radius 28, height 54, degradê verde)
                      _animarBloco(
                        4,
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [_verde, _verdeBotaoFim],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            ),
                            borderRadius: BorderRadius.circular(28),
                            boxShadow: [
                              BoxShadow(
                                color: _verde.withValues(alpha: 0.26),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(28),
                              onTap: _entrando ? null : _fazerLogin,
                              child: SizedBox(
                                width: double.infinity,
                                height: 54,
                                child: Center(
                                  child: _entrando
                                      ? const SizedBox(
                                          width: 22,
                                          height: 22,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2.4,
                                            color: Colors.white,
                                          ),
                                        )
                                      : Text(
                                          'Entrar',
                                          style: GoogleFonts.inter(
                                            color: Colors.white,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: -0.1,
                                          ),
                                        ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 26),

                      // Divisor horizontal fino com "Ou continue com"
                      _animarBloco(
                        5,
                        Row(
                          children: [
                            const Expanded(
                              child: Divider(color: _borda, thickness: 1),
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 14),
                              child: Text(
                                'Ou continue com',
                                style: GoogleFonts.inter(
                                  color: _textoSuave,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            const Expanded(
                              child: Divider(color: _borda, thickness: 1),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Botão único largo de login com Google + Rodapé
                      _animarBloco(
                        6,
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _botaoContinuarComGoogle(),
                            const SizedBox(height: 26),
                            Center(
                              child: TextButton(
                                style: TextButton.styleFrom(
                                  minimumSize: const Size(44, 44),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                ),
                                onPressed: () {
                                  HapticFeedback.selectionClick();
                                  context.pushNamed(
                                    CadastroPessoalPageWidget.routeName,
                                  );
                                },
                                child: RichText(
                                  text: TextSpan(
                                    style: GoogleFonts.inter(
                                      color: _textoSuave,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    children: [
                                      const TextSpan(
                                        text: 'Não tem uma conta? ',
                                      ),
                                      TextSpan(
                                        text: 'Cadastre-se',
                                        style: GoogleFonts.inter(
                                          color: _verde,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Ícone oficial colorido do Google "G" desenhado em vetores limpos.
class _GoogleLogoColoridoPainter extends CustomPainter {
  const _GoogleLogoColoridoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final double stroke = w * 0.19;
    final rect = Rect.fromLTWH(
      stroke * 0.6,
      stroke * 0.6,
      w - stroke * 1.2,
      h - stroke * 1.2,
    );

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;

    // Vermelho (topo)
    paint.color = const Color(0xFFEA4335);
    canvas.drawArc(rect, -2.55, 1.92, false, paint);

    // Amarelo (esquerda)
    paint.color = const Color(0xFFFBBC05);
    canvas.drawArc(rect, 2.45, 1.32, false, paint);

    // Verde (base)
    paint.color = const Color(0xFF34A853);
    canvas.drawArc(rect, 0.72, 1.76, false, paint);

    // Azul (direita + barra horizontal do G)
    paint.color = const Color(0xFF4285F4);
    canvas.drawArc(rect, -0.18, 0.94, false, paint);

    final barPaint = Paint()
      ..color = const Color(0xFF4285F4)
      ..style = PaintingStyle.fill;
    canvas.drawRect(
      Rect.fromLTWH(w * 0.50, h * 0.415, w * 0.44, h * 0.175),
      barPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
