import '/auth/custom_auth/auth_util.dart';
import '/backend/api_requests/api_calls.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/custom_code/actions/index.dart' as actions;
import '/custom_code/widgets/index.dart' as custom_widgets;
import '/flutter_flow/custom_functions.dart' as functions;
import '/index.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'cadastro_endereco_page.dart';
import 'cadastro_pessoal_page_model.dart';
export 'cadastro_pessoal_page_model.dart';

/// Página moderna de Cadastro / Criar Conta Sabor Mineiro (mesmo cabeçalho curvo do Login)
class CadastroPessoalPageWidget extends StatefulWidget {
  const CadastroPessoalPageWidget({super.key});

  static String routeName = 'CadastroPessoalPage';
  static String routePath = '/cadastroPessoalPage';

  @override
  State<CadastroPessoalPageWidget> createState() =>
      _CadastroPessoalPageWidgetState();
}

class _CadastroPessoalPageWidgetState extends State<CadastroPessoalPageWidget>
    with RouteAware {
  static const Color _verde = Color(0xFF1B3B1A);
  static const Color _verdeHeaderFim = Color(0xFF2C5E2A);
  static const Color _verdeBotaoFim = Color(0xFF2E632B);
  static const Color _dourado = Color(0xFFE89B25);
  static const Color _campoFundo = Color(0xFFF3F4F6);
  static const Color _borda = Color(0xFFE5E7EB);
  static const Color _texto = Color(0xFF111827);
  static const Color _textoSuave = Color(0xFF6B7280);
  static const Color _iconeOlho = Color(0xFF4B5563);
  static const Color _erro = Color(0xFFD9381E);

  static final RegExp _emailRegex =
      RegExp(r'^[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$');

  late CadastroPessoalPageModel _model;
  final scaffoldKey = GlobalKey<ScaffoldState>();

  final TextEditingController _confirmarSenhaCtrl = TextEditingController();
  bool _mostrarConfirmarSenha = false;
  bool _enviando = false;
  bool _entrandoGoogle = false;

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => CadastroPessoalPageModel());

    _model.nomeCompletoFielTextController ??= TextEditingController()
      ..addListener(() {
        debugLogWidgetClass(_model);
      });
    _model.nomeCompletoFielFocusNode ??= FocusNode();

    _model.emailFieldTextController ??= TextEditingController()
      ..addListener(() {
        debugLogWidgetClass(_model);
      });
    _model.emailFieldFocusNode ??= FocusNode();

    _model.cPFfieldTextController ??= TextEditingController()
      ..addListener(() {
        debugLogWidgetClass(_model);
      });
    _model.cPFfieldFocusNode ??= FocusNode();

    _model.celularFieldTextController ??= TextEditingController()
      ..addListener(() {
        debugLogWidgetClass(_model);
      });
    _model.celularFieldFocusNode ??= FocusNode();

    _model.senhaFieldTextController ??= TextEditingController()
      ..addListener(() {
        debugLogWidgetClass(_model);
        if (mounted) setState(() {});
      });
    _model.senhaFieldFocusNode ??= FocusNode();

    _confirmarSenhaCtrl.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    _confirmarSenhaCtrl.dispose();
    _model.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(CadastroPessoalPageWidget oldWidget) {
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

  void _avisar(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: _erro,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          duration: const Duration(milliseconds: 3500),
          content: Text(
            msg,
            style: GoogleFonts.inter(
              color: Colors.white,
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
  }

  Future<void> _enviarCadastro() async {
    if (_enviando) return;
    FocusScope.of(context).unfocus();

    final nome = _model.nomeCompletoFielTextController.text.trim();
    final email = _model.emailFieldTextController.text.trim().toLowerCase();
    final cpf =
        _model.cPFfieldTextController.text.replaceAll(RegExp(r'\D'), '');
    final celular = _model.celularFieldTextController.text.trim();
    final celularDigitos = celular.replaceAll(RegExp(r'\D'), '');
    final senha = _model.senhaFieldTextController.text;
    final confirmar = _confirmarSenhaCtrl.text;

    if (nome.length < 3) {
      _avisar('Informe seu nome completo.');
      return;
    }
    if (!_emailRegex.hasMatch(email)) {
      _avisar('Informe um e-mail válido.');
      return;
    }
    if (cpf.length != 11) {
      _avisar('Informe um CPF válido com 11 números.');
      return;
    }
    if (celularDigitos.length < 10) {
      _avisar('Informe um telefone válido com DDD.');
      return;
    }
    final bool senhaOk = senha.length >= 8 &&
        functions.temMaiuscula(senha) &&
        functions.temNumero(senha) &&
        functions.temEspecial(senha);
    if (!senhaOk) {
      _avisar(
        'A senha deve ter 8+ caracteres, 1 letra maiúscula, 1 número e 1 símbolo.',
      );
      return;
    }
    if (senha != confirmar) {
      _avisar('As senhas digitadas não coincidem.');
      return;
    }

    HapticFeedback.lightImpact();
    safeSetState(() => _enviando = true);

    try {
      _model.respostacpf = await ValidarcpfCall.call(cpf: cpf);
      if (!(ValidarcpfCall.valido((_model.respostacpf?.jsonBody ?? '')) ??
          false)) {
        _avisar('CPF inválido. Confira os números digitados.');
        return;
      }

      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => CadastroEnderecoPage(
            nome: nome,
            email: email,
            cpf: cpf,
            celular: celular,
            senha: senha,
          ),
        ),
      );
    } finally {
      if (mounted) safeSetState(() => _enviando = false);
    }
  }

  Future<void> _continuarComGoogle() async {
    if (_entrandoGoogle || _enviando) return;
    FocusScope.of(context).unfocus();
    HapticFeedback.lightImpact();
    safeSetState(() => _entrandoGoogle = true);

    try {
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
        _avisar('Não foi possível continuar com o Google agora. Tente novamente.');
      }
    } finally {
      if (mounted) safeSetState(() => _entrandoGoogle = false);
    }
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
        fontSize: 14.5,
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
        vertical: 16,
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

  Widget _itemRegraSenha(String label, bool ok) {
    return Row(
      mainAxisSize: MainAxisSize.max,
      children: [
        Icon(
          ok
              ? Icons.check_circle_rounded
              : Icons.radio_button_unchecked_rounded,
          size: 15,
          color: ok ? _verde : const Color(0xFF9CA3AF),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            style: GoogleFonts.inter(
              color: ok ? _verde : _textoSuave,
              fontSize: 12.5,
              fontWeight: ok ? FontWeight.w600 : FontWeight.w500,
              height: 1.25,
            ),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ],
    );
  }

  Widget _blocoValidacaoSenha({
    required bool temSenha,
    required bool tem8,
    required bool temMaiusc,
    required bool temNum,
    required bool temEsp,
  }) {
    final int atendidas =
        (tem8 ? 1 : 0) + (temMaiusc ? 1 : 0) + (temNum ? 1 : 0) + (temEsp ? 1 : 0);

    final Color corAtiva = atendidas == 0
        ? const Color(0xFFE5E7EB)
        : (atendidas <= 2 ? _dourado : _verde);

    final String rotuloForca = !temSenha
        ? ''
        : (atendidas <= 1
            ? 'Fraca'
            : (atendidas == 2
                ? 'Média'
                : (atendidas == 3 ? 'Forte' : 'Excelente')));

    final Color corRotulo = atendidas == 0
        ? _textoSuave
        : (atendidas <= 2 ? _dourado : _verde);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Row(
                  children: List.generate(4, (idx) {
                    final bool preenchido = idx < atendidas;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(right: idx < 3 ? 6 : 0),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                          height: 4,
                          decoration: BoxDecoration(
                            color: preenchido
                                ? corAtiva
                                : const Color(0xFFE5E7EB),
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 60,
                child: AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOutCubic,
                  style: GoogleFonts.inter(
                    color: corRotulo,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.1,
                  ),
                  child: Text(
                    rotuloForca,
                    textAlign: TextAlign.right,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _itemRegraSenha('8+ caracteres', tem8)),
              const SizedBox(width: 12),
              Expanded(child: _itemRegraSenha('1 maiúscula', temMaiusc)),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(child: _itemRegraSenha('1 número', temNum)),
              const SizedBox(width: 12),
              Expanded(child: _itemRegraSenha('1 símbolo', temEsp)),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    DebugFlutterFlowModelContext.maybeOf(context)
        ?.parentModelCallback
        ?.call(_model);
    debugLogWidgetClass(_model);

    final bottomInset = MediaQuery.paddingOf(context).bottom;

    final senha = _model.senhaFieldTextController.text;
    final confirmar = _confirmarSenhaCtrl.text;
    final bool tem8 = senha.length >= 8;
    final bool temMaiusc = functions.temMaiuscula(senha);
    final bool temNum = functions.temNumero(senha);
    final bool temEsp = functions.temEspecial(senha);
    final bool confPreenchida = confirmar.isNotEmpty;
    final bool senhasIguais = confPreenchida && senha == confirmar;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
          FocusManager.instance.primaryFocus?.unfocus();
        },
        child: Scaffold(
          key: scaffoldKey,
          backgroundColor: _verde,
          body: SafeArea(
            bottom: false,
            child: Container(
              color: Colors.white,
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Mesmo cabeçalho curvo em degradê verde do Login (#1B3B1A -> #2C5E2A)
                    Container(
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
                      padding: const EdgeInsets.fromLTRB(22, 10, 14, 22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Material(
                        color: Colors.white.withValues(alpha: 0.14),
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () async {
                            HapticFeedback.lightImpact();
                            _model.consegueVoltar =
                                await actions.podeVoltar(context);
                            if (!context.mounted) return;
                            if (_model.consegueVoltar ?? false) {
                              context.pop();
                            } else {
                              context.goNamed(SplashPageWidget.routeName);
                            }
                            safeSetState(() {});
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
                      const SizedBox(height: 8),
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
                                      fontSize: 26,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: -0.6,
                                      height: 1.08,
                                    ),
                                    children: const [
                                      TextSpan(
                                        text: 'Sabor\n',
                                        style: TextStyle(color: Colors.white),
                                      ),
                                      TextSpan(
                                        text: 'Local',
                                        style: TextStyle(color: Colors.white),
                                      ),
                                      TextSpan(
                                        text: '.',
                                        style: TextStyle(color: _dourado),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Comida mineira artesanal,\nquentinha na sua porta.',
                                  style: GoogleFonts.inter(
                                    color:
                                        Colors.white.withValues(alpha: 0.84),
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    height: 1.35,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                          const custom_widgets.MotoSaborMineiroIllustration(
                            width: 132,
                            height: 106,
                            sobreFundoEscuro: true,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Formulário em branco puro
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    24,
                    26,
                    24,
                    bottomInset + 24,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Criar sua conta',
                        style: GoogleFonts.inter(
                          color: _texto,
                          fontSize: 25,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 20),

                      SizedBox(
                        height: 54,
                        child: TextFormField(
                          controller: _model.nomeCompletoFielTextController,
                          focusNode: _model.nomeCompletoFielFocusNode,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.next,
                          style: GoogleFonts.inter(
                            color: _texto,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w500,
                          ),
                          cursorColor: _verde,
                          decoration: _decoracaoCampo(
                            hint: 'Nome completo',
                            prefixIcon: Icons.person_outline_rounded,
                          ),
                          validator: _model
                              .nomeCompletoFielTextControllerValidator
                              .asValidator(context),
                        ),
                      ),
                      const SizedBox(height: 12),

                      SizedBox(
                        height: 54,
                        child: TextFormField(
                          controller: _model.emailFieldTextController,
                          focusNode: _model.emailFieldFocusNode,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          style: GoogleFonts.inter(
                            color: _texto,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w500,
                          ),
                          cursorColor: _verde,
                          decoration: _decoracaoCampo(
                            hint: 'E-mail',
                            prefixIcon: Icons.mail_outline_rounded,
                          ),
                          validator: _model.emailFieldTextControllerValidator
                              .asValidator(context),
                        ),
                      ),
                      const SizedBox(height: 12),

                      SizedBox(
                        height: 54,
                        child: TextFormField(
                          controller: _model.cPFfieldTextController,
                          focusNode: _model.cPFfieldFocusNode,
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.next,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'[0-9.\-]'),
                            ),
                            LengthLimitingTextInputFormatter(14),
                          ],
                          style: GoogleFonts.inter(
                            color: _texto,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w500,
                          ),
                          cursorColor: _verde,
                          decoration: _decoracaoCampo(
                            hint: 'CPF (000.000.000-00)',
                            prefixIcon: Icons.badge_outlined,
                          ),
                          validator: _model.cPFfieldTextControllerValidator
                              .asValidator(context),
                        ),
                      ),
                      const SizedBox(height: 12),

                      SizedBox(
                        height: 54,
                        child: TextFormField(
                          controller: _model.celularFieldTextController,
                          focusNode: _model.celularFieldFocusNode,
                          keyboardType: TextInputType.phone,
                          textInputAction: TextInputAction.next,
                          style: GoogleFonts.inter(
                            color: _texto,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w500,
                          ),
                          cursorColor: _verde,
                          decoration: _decoracaoCampo(
                            hint: 'Telefone / WhatsApp',
                            prefixIcon: Icons.phone_outlined,
                          ),
                          validator: _model.celularFieldTextControllerValidator
                              .asValidator(context),
                        ),
                      ),
                      const SizedBox(height: 12),

                      SizedBox(
                        height: 54,
                        child: TextFormField(
                          controller: _model.senhaFieldTextController,
                          focusNode: _model.senhaFieldFocusNode,
                          obscureText: !_model.senhaFieldVisibility,
                          textInputAction: TextInputAction.next,
                          style: GoogleFonts.inter(
                            color: _texto,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w500,
                          ),
                          cursorColor: _verde,
                          decoration: _decoracaoCampo(
                            hint: 'Senha',
                            prefixIcon: Icons.lock_outline_rounded,
                            suffixIcon: IconButton(
                              focusNode:
                                  _model.senhaFieldPasswordVisibilityFocusNode,
                              tooltip: _model.senhaFieldVisibility
                                  ? 'Ocultar senha'
                                  : 'Mostrar senha',
                              onPressed: () => safeSetState(
                                () => _model.senhaFieldVisibility =
                                    !_model.senhaFieldVisibility,
                              ),
                              icon: Icon(
                                _model.senhaFieldVisibility
                                    ? Icons.visibility_rounded
                                    : Icons.visibility_off_rounded,
                                color: _iconeOlho,
                                size: 22,
                              ),
                            ),
                          ),
                          validator: _model.senhaFieldTextControllerValidator
                              .asValidator(context),
                        ),
                      ),
                      const SizedBox(height: 10),
                      _blocoValidacaoSenha(
                        temSenha: senha.isNotEmpty,
                        tem8: tem8,
                        temMaiusc: temMaiusc,
                        temNum: temNum,
                        temEsp: temEsp,
                      ),
                      const SizedBox(height: 14),

                      SizedBox(
                        height: 54,
                        child: TextFormField(
                          controller: _confirmarSenhaCtrl,
                          obscureText: !_mostrarConfirmarSenha,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => _enviarCadastro(),
                          style: GoogleFonts.inter(
                            color: _texto,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w500,
                          ),
                          cursorColor: _verde,
                          decoration: _decoracaoCampo(
                            hint: 'Confirmar senha',
                            prefixIcon: Icons.lock_outline_rounded,
                            suffixIcon: IconButton(
                              tooltip: _mostrarConfirmarSenha
                                  ? 'Ocultar senha'
                                  : 'Mostrar senha',
                              onPressed: () => safeSetState(
                                () => _mostrarConfirmarSenha =
                                    !_mostrarConfirmarSenha,
                              ),
                              icon: Icon(
                                _mostrarConfirmarSenha
                                    ? Icons.visibility_rounded
                                    : Icons.visibility_off_rounded,
                                color: _iconeOlho,
                                size: 22,
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (confPreenchida && !senhasIguais) ...[
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(
                              Icons.info_outline_rounded,
                              size: 14,
                              color: _erro,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              'As senhas não coincidem.',
                              style: GoogleFonts.inter(
                                color: _erro,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 22),

                      // Botão principal largo em pílula com degradê verde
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
                              color: _verde.withValues(alpha: 0.24),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(28),
                            onTap: _enviando ? null : _enviarCadastro,
                            child: SizedBox(
                              width: double.infinity,
                              height: 54,
                              child: Center(
                                child: _enviando
                                    ? const SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.4,
                                          color: Colors.white,
                                        ),
                                      )
                                    : Text(
                                        'Continuar',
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
                      const SizedBox(height: 20),

                      // Divisor "Ou continue com" + botão único largo Google
                      Row(
                        children: [
                          const Expanded(
                            child: Divider(color: _borda, thickness: 1),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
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
                      const SizedBox(height: 16),

                      Material(
                        color: _campoFundo,
                        borderRadius: BorderRadius.circular(28),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(28),
                          onTap: (_entrandoGoogle || _enviando)
                              ? null
                              : _continuarComGoogle,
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
                                          painter:
                                              _GoogleLogoCadastroPainter(),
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
                      ),
                      const SizedBox(height: 16),

                      // Rodapé limpo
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
                            context.goNamed(LoginPageWidget.routeName);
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
                                  text: 'Já tem uma conta? ',
                                ),
                                TextSpan(
                                  text: 'Entrar',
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
        ),
      ),
    ),
  ),
);
  }
}

class _GoogleLogoCadastroPainter extends CustomPainter {
  const _GoogleLogoCadastroPainter();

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

    paint.color = const Color(0xFFEA4335);
    canvas.drawArc(rect, -2.55, 1.92, false, paint);

    paint.color = const Color(0xFFFBBC05);
    canvas.drawArc(rect, 2.45, 1.32, false, paint);

    paint.color = const Color(0xFF34A853);
    canvas.drawArc(rect, 0.72, 1.76, false, paint);

    paint.color = const Color(0xFF4285F4);
    canvas.drawArc(rect, -0.18, 0.94, false, paint);

    canvas.drawRect(
      Rect.fromLTWH(w * 0.50, h * 0.415, w * 0.44, h * 0.175),
      Paint()
        ..color = const Color(0xFF4285F4)
        ..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
