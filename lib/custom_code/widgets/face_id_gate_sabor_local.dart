import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:local_auth/local_auth.dart';

import '/auth/custom_auth/auth_util.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';

/// Tela de desbloqueio biométrico (Face ID / Touch ID) exibida na abertura do app
/// quando existe sessão ativa e `keep_logged_in == true`.
/// Libera a `HomePageWidget` somente após retorno `true` da biometria.
class FaceIdGateSaborLocal extends StatefulWidget {
  const FaceIdGateSaborLocal({super.key});

  @override
  State<FaceIdGateSaborLocal> createState() => _FaceIdGateSaborLocalState();
}

class _FaceIdGateSaborLocalState extends State<FaceIdGateSaborLocal> {
  static const Color _verde = Color(0xFF1B3B1A);
  static const Color _dourado = Color(0xFFE89B25);
  static const Color _texto = Color(0xFF111827);
  static const Color _textoSuave = Color(0xFF6B7280);

  final LocalAuthentication _localAuth = LocalAuthentication();

  bool _desbloqueado = false;
  bool _autenticando = true;
  String? _mensagemStatus;

  @override
  void initState() {
    super.initState();
    if (authManager.biometriaVerificadaNaSessao) {
      _desbloqueado = true;
      _autenticando = false;
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _solicitarBiometria();
    });
  }

  Future<void> _solicitarBiometria() async {
    if (!mounted) return;
    setState(() {
      _autenticando = true;
      _mensagemStatus = null;
    });

    try {
      final bool podeChecar = await _localAuth.canCheckBiometrics;
      final bool suportado = await _localAuth.isDeviceSupported();

      if (!podeChecar && !suportado) {
        _liberarAcesso();
        return;
      }

      final bool autenticado = await _localAuth.authenticate(
        localizedReason: 'Confirme seu Face ID para acessar o Sabor Local',
        options: const AuthenticationOptions(
          biometricOnly: false,
          stickyAuth: true,
        ),
      );

      if (!mounted) return;
      if (autenticado) {
        HapticFeedback.lightImpact();
        _liberarAcesso();
      } else {
        setState(() {
          _autenticando = false;
          _mensagemStatus =
              'Autenticação cancelada. Confirme com o Face ID ou entre com outra conta.';
        });
      }
    } on PlatformException {
      if (!mounted) return;
      setState(() {
        _autenticando = false;
        _mensagemStatus =
            'Não foi possível validar o Face ID agora. Tente novamente ou entre com outra conta.';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _autenticando = false;
        _mensagemStatus =
            'Não foi possível iniciar o Face ID. Tente novamente ou entre com outra conta.';
      });
    }
  }

  void _liberarAcesso() {
    AppStateNotifier.instance.confirmarDesbloqueioBiometrico();
    if (!mounted) return;
    setState(() {
      _desbloqueado = true;
      _autenticando = false;
    });
  }

  Future<void> _entrarComOutraConta() async {
    HapticFeedback.selectionClick();
    try {
      await authManager.signOut();
    } catch (_) {}
    if (!mounted) return;
    context.goNamed(LoginPageWidget.routeName);
  }

  @override
  Widget build(BuildContext context) {
    if (_desbloqueado) {
      return const HomePageWidget();
    }

    if (_autenticando) {
      return Scaffold(
        backgroundColor: const Color(0xFFF6F7F9),
        body: Center(
          child: Container(
            width: 104,
            height: 104,
            decoration: BoxDecoration(
              color: const Color(0xFFFAF6EE),
              shape: BoxShape.circle,
              border: Border.all(
                color: _dourado.withValues(alpha: 0.45),
                width: 2.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: _verde.withValues(alpha: 0.08),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Image.asset(
              'assets/images/sabor_local_recortado.png',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Image.asset(
                'assets/images/Sabor_Local__Tradio_Mineira.png',
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7F9),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              // Logo oficial Sabor Mineiro com emblema de Face ID
              Center(
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 112,
                      height: 112,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFAF6EE),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _dourado.withValues(alpha: 0.45),
                          width: 2.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: _verde.withValues(alpha: 0.10),
                            blurRadius: 22,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Image.asset(
                        'assets/images/sabor_local_recortado.png',
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Image.asset(
                          'assets/images/Sabor_Local__Tradio_Mineira.png',
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.restaurant_rounded,
                            color: _verde,
                            size: 46,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: -4,
                      bottom: -4,
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: _verde,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                        ),
                        child: const Icon(
                          Icons.face_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: GoogleFonts.inter(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.6,
                    height: 1.1,
                  ),
                  children: const [
                    TextSpan(
                      text: 'Sabor ',
                      style: TextStyle(color: _verde),
                    ),
                    TextSpan(
                      text: 'Local',
                      style: TextStyle(color: _dourado),
                    ),
                    TextSpan(
                      text: '.',
                      style: TextStyle(color: _verde),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Acesso protegido por Face ID',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  color: _texto,
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              if (_mensagemStatus != null)
                Container(
                  margin: const EdgeInsets.only(top: 6),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    _mensagemStatus!,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      color: _textoSuave,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      height: 1.38,
                    ),
                  ),
                ),
              const Spacer(),
              SizedBox(
                height: 54,
                child: FilledButton.icon(
                  onPressed: _solicitarBiometria,
                  style: FilledButton.styleFrom(
                    backgroundColor: _verde,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                  ),
                  icon: const Icon(Icons.face_rounded, size: 22),
                  label: Text(
                    'Desbloquear com Face ID',
                    style: GoogleFonts.inter(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 50,
                child: OutlinedButton(
                  onPressed: _entrarComOutraConta,
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: _verde,
                    side: const BorderSide(
                      color: Color(0xFFE5E7EB),
                      width: 1.2,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                  ),
                  child: Text(
                    'Entrar com outra conta',
                    style: GoogleFonts.inter(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
