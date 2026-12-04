// Automatic FlutterFlow imports
import '/flutter_flow/ff_builtin_enums.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/custom_code/widgets/index.dart'; // Imports other custom widgets
import '/custom_code/actions/index.dart'; // Imports custom actions
import '/flutter_flow/custom_functions.dart'; // Imports custom functions
import 'package:flutter/material.dart' hide RepeatMode;
// Begin custom widget code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

import 'package:lottie/lottie.dart';

class SplashSaborLocal extends StatefulWidget {
  const SplashSaborLocal({
    super.key,
    this.width,
    this.height,
  });

  final double? width;
  final double? height;

  @override
  State<SplashSaborLocal> createState() => _SplashSaborLocalState();
}

class _SplashSaborLocalState extends State<SplashSaborLocal>
    with TickerProviderStateMixin {
  static const Color _painelCreme = Color(0xFFFAF6EE);
  static const Color _verde = Color(0xFF1B3B1A);
  static const Color _terracota = Color(0xFF8B3E1D);
  static const Color _dourado = Color(0xFFE89B25);
  static const Color _textoSuave = Color(0xFF4A453E);
  static const Color _borda = Color(0xFFE5DEC9);
  static const Color _contornoBag = Color(0xFF263238);

  // Trajetória exata (wx, wy, angRad) do centro da lateral da bag cinza (391.365, 299.10)
  // amostrada a cada 5 frames de f=100..400 no canvas 750x500 do Lottie.
  static const List<List<double>> _bagKeyframes = [
    [299.69, 299.23, 0.0000],
    [300.27, 299.88, 0.0000],
    [301.38, 300.53, 0.0000],
    [302.71, 299.88, 0.0000],
    [304.17, 299.23, 0.0000],
    [305.71, 299.88, 0.0000],
    [307.29, 300.53, 0.0000],
    [308.90, 299.88, 0.0000],
    [310.53, 299.23, 0.0000],
    [312.16, 299.23, 0.0000],
    [313.77, 299.23, 0.0000],
    [315.37, 299.88, 0.0000],
    [316.91, 300.53, 0.0000],
    [318.39, 299.88, 0.0000],
    [319.75, 299.23, 0.0000],
    [320.92, 299.88, 0.0000],
    [321.66, 300.53, 0.0000],
    [322.77, 300.03, -0.0013],
    [326.12, 299.89, -0.0058],
    [331.36, 300.71, -0.0229],
    [336.44, 298.95, -0.1074],
    [344.16, 297.13, -0.1660],
    [356.35, 298.38, -0.1304],
    [370.26, 301.80, -0.0608],
    [382.71, 303.77, -0.0297],
    [393.30, 303.38, -0.0297],
    [402.75, 302.74, -0.0297],
    [410.84, 302.62, -0.0297],
    [417.47, 302.62, -0.0297],
    [422.65, 303.15, -0.0297],
    [426.43, 303.82, -0.0297],
    [428.90, 303.44, -0.0297],
    [430.15, 302.80, -0.0297],
    [429.64, 303.16, -0.0293],
    [428.23, 303.58, -0.0272],
    [426.48, 302.70, -0.0230],
    [424.40, 301.31, -0.0167],
    [421.94, 300.85, -0.0094],
    [419.01, 300.78, -0.0032],
    [415.55, 300.03, -0.0002],
    [412.02, 299.36, 0.0000],
    [409.04, 299.75, 0.0000],
    [405.72, 300.40, 0.0000],
    [401.80, 300.01, 0.0000],
    [397.15, 299.36, 0.0000],
    [391.63, 299.23, 0.0000],
    [385.07, 299.23, 0.0000],
    [377.13, 299.75, 0.0000],
    [368.48, 300.40, 0.0000],
    [359.57, 300.01, 0.0000],
    [350.62, 299.36, 0.0000],
    [341.86, 299.75, 0.0000],
    [333.51, 300.40, 0.0000],
    [325.96, 300.01, 0.0000],
    [319.57, 299.36, 0.0000],
    [313.97, 299.62, 0.0000],
    [309.24, 300.27, 0.0000],
    [305.44, 300.14, 0.0000],
    [302.59, 299.49, 0.0000],
    [300.68, 299.23, 0.0000],
    [299.69, 299.23, 0.0000],
  ];

  late final AnimationController _controller;
  late final AnimationController _lottieController;

  late final Animation<double> _sceneEntryFade;
  late final Animation<double> _sceneEntryScale;
  late final Animation<double> _sceneExitFade;

  late final Animation<Offset> _sheetSlide;
  late final Animation<double> _titleFade;
  late final Animation<Offset> _titleSlide;
  late final Animation<double> _subtitleFade;
  late final Animation<Offset> _subtitleSlide;
  late final Animation<double> _bodyFade;
  late final Animation<Offset> _bodySlide;
  late final Animation<double> _buttonsFade;
  late final Animation<Offset> _buttonsSlide;

  @override
  void initState() {
    super.initState();

    _lottieController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 6000),
    );

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 6800),
    );

    _sceneEntryFade = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.11, curve: Curves.easeOutCubic),
      ),
    );

    _sceneEntryScale = Tween<double>(
      begin: 0.90,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.11, curve: Curves.easeOutCubic),
      ),
    );

    _sceneExitFade = Tween<double>(
      begin: 1.0,
      end: 0.0,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.76, 0.88, curve: Curves.easeOut),
      ),
    );

    _sheetSlide = Tween<Offset>(
      begin: const Offset(0, 1.0),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.88, 0.97, curve: Curves.easeOutQuart),
      ),
    );

    _titleFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.90, 0.96, curve: Curves.easeOut),
    );
    _titleSlide = Tween<Offset>(
      begin: const Offset(0, 0.22),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.90, 0.96, curve: Curves.easeOutCubic),
      ),
    );

    _subtitleFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.92, 0.98, curve: Curves.easeOut),
    );
    _subtitleSlide = Tween<Offset>(
      begin: const Offset(0, 0.22),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.92, 0.98, curve: Curves.easeOutCubic),
      ),
    );

    _bodyFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.93, 0.99, curve: Curves.easeOut),
    );
    _bodySlide = Tween<Offset>(
      begin: const Offset(0, 0.22),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.93, 0.99, curve: Curves.easeOutCubic),
      ),
    );

    _buttonsFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.95, 1.0, curve: Curves.easeOut),
    );
    _buttonsSlide = Tween<Offset>(
      begin: const Offset(0, 0.18),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.95, 1.0, curve: Curves.easeOutCubic),
      ),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _lottieController.repeat();
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _lottieController.dispose();
    _controller.dispose();
    super.dispose();
  }

  List<double> _interpolarPoseBag(double progress) {
    final u = (progress.clamp(0.0, 1.0)) * (_bagKeyframes.length - 1);
    final idx = u.floor().clamp(0, _bagKeyframes.length - 2);
    final frac = u - idx;
    final a = _bagKeyframes[idx];
    final b = _bagKeyframes[idx + 1];
    return [
      a[0] + (b[0] - a[0]) * frac,
      a[1] + (b[1] - a[1]) * frac,
      a[2] + (b[2] - a[2]) * frac,
    ];
  }

  Widget _staggered({
    required Animation<double> fade,
    required Animation<Offset> slide,
    required Widget child,
  }) {
    return FadeTransition(
      opacity: fade,
      child: SlideTransition(
        position: slide,
        child: child,
      ),
    );
  }

  Widget _logoPreenchidaBag({
    required double width,
    required double height,
    required double radius,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: _painelCreme,
        borderRadius: BorderRadius.circular(radius),
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: _contornoBag,
          width: 1.8,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Image.asset(
          'assets/images/sabor_local_recortado.png',
          width: width,
          height: height,
          fit: BoxFit.cover,
          alignment: const Alignment(0.0, -0.14),
          errorBuilder: (_, __, ___) => Image.asset(
            'assets/images/Sabor_Local__Tradio_Mineira.png',
            width: width,
            height: height,
            fit: BoxFit.cover,
            alignment: const Alignment(0.0, -0.06),
            errorBuilder: (_, __, ___) => Image.asset(
              'assets/images/png.png',
              width: width,
              height: height,
              fit: BoxFit.cover,
            ),
          ),
        ),
      ),
    );
  }

  Widget _assinaturaMarca() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        RichText(
          textAlign: TextAlign.center,
          text: const TextSpan(
            style: TextStyle(
              fontSize: 32,
              letterSpacing: -0.6,
              height: 1.1,
            ),
            children: [
              TextSpan(
                text: 'Sabor',
                style: TextStyle(
                  color: _verde,
                  fontWeight: FontWeight.w900,
                ),
              ),
              TextSpan(
                text: ' Local',
                style: TextStyle(
                  color: _dourado,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return SizedBox(
      width: widget.width ?? double.infinity,
      height: widget.height ?? double.infinity,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final maxWidth = constraints.maxWidth.isFinite
              ? constraints.maxWidth
              : MediaQuery.of(context).size.width;
          final maxHeight = constraints.maxHeight.isFinite
              ? constraints.maxHeight
              : MediaQuery.of(context).size.height;
          final compact = maxHeight < 700;

          final illusWidth = maxWidth;
          final illusHeight = maxWidth * 0.74;
          final lottieScale = 1.32 * (illusWidth / 750.0);
          final bagWidth = 98.252 * lottieScale;
          final bagHeight = 69.30 * lottieScale;
          final bagRadius = 8.60 * lottieScale;

          return Stack(
            fit: StackFit.expand,
            children: [
              // Cena 1: Lottie sincronizado frame a frame com a logo preenchida na bag cinza
              IgnorePointer(
                ignoring: true,
                child: FadeTransition(
                  opacity: _sceneExitFade,
                  child: Container(
                    width: double.infinity,
                    height: double.infinity,
                    color: Colors.transparent,
                    alignment: Alignment.center,
                    child: FadeTransition(
                      opacity: _sceneEntryFade,
                      child: ScaleTransition(
                        scale: _sceneEntryScale,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ClipRect(
                              child: SizedBox(
                                width: illusWidth,
                                height: illusHeight,
                                child: Stack(
                                  clipBehavior: Clip.hardEdge,
                                  alignment: Alignment.center,
                                  children: [
                                    Transform.scale(
                                      scale: 1.32,
                                      child: Lottie.asset(
                                        'assets/jsons/splash_sabor_local.json',
                                        controller: _lottieController,
                                        width: illusWidth,
                                        height: illusWidth * (500.0 / 750.0),
                                        fit: BoxFit.fill,
                                      ),
                                    ),
                                    AnimatedBuilder(
                                      animation: _lottieController,
                                      builder: (context, child) {
                                        final pose = _interpolarPoseBag(
                                            _lottieController.value);
                                        final cx = (illusWidth * 0.5) +
                                            (pose[0] - 375.0) * lottieScale;
                                        final cy = (illusHeight * 0.5) +
                                            (pose[1] - 250.0) * lottieScale;
                                        return Positioned(
                                          left: cx - (bagWidth * 0.5),
                                          top: cy - (bagHeight * 0.5),
                                          child: Transform.rotate(
                                            angle: pose[2],
                                            alignment: Alignment.center,
                                            child: child,
                                          ),
                                        );
                                      },
                                      child: _logoPreenchidaBag(
                                        width: bagWidth,
                                        height: bagHeight,
                                        radius: bagRadius,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            _assinaturaMarca(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Painel inferior #FAF6EE encostado até a base da tela
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: SlideTransition(
                  position: _sheetSlide,
                  child: Container(
                    width: double.infinity,
                    constraints: BoxConstraints(
                      maxHeight: maxHeight * 0.56,
                    ),
                    decoration: BoxDecoration(
                      color: _painelCreme,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(32),
                      ),
                      border: const Border(
                        top: BorderSide(color: _borda, width: 1),
                        left: BorderSide(color: _borda, width: 1),
                        right: BorderSide(color: _borda, width: 1),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.12),
                          blurRadius: 24,
                          offset: const Offset(0, -6),
                        ),
                      ],
                    ),
                    child: SingleChildScrollView(
                      physics: const ClampingScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(
                        24,
                        compact ? 24 : 30,
                        24,
                        (compact ? 22 : 28) + bottomInset,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _staggered(
                            fade: _titleFade,
                            slide: _titleSlide,
                            child: const Text(
                              'Bem-Vindos!',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: _verde,
                                fontSize: 28,
                                fontWeight: FontWeight.w700,
                                height: 1.15,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          _staggered(
                            fade: _subtitleFade,
                            slide: _subtitleSlide,
                            child: const Text(
                              'Comida mineira com tradição',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: _terracota,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                height: 1.3,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          _staggered(
                            fade: _bodyFade,
                            slide: _bodySlide,
                            child: const Text(
                              'Há 5 anos trazendo sabor que acolhe, receitas que contam histórias',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: _textoSuave,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w400,
                                height: 1.45,
                              ),
                            ),
                          ),
                          SizedBox(height: compact ? 20 : 24),
                          _staggered(
                            fade: _buttonsFade,
                            slide: _buttonsSlide,
                            child: Row(
                              children: [
                                Expanded(
                                  child: SizedBox(
                                    height: 50,
                                    child: FilledButton(
                                      style: FilledButton.styleFrom(
                                        backgroundColor: _verde,
                                        foregroundColor: Colors.white,
                                        elevation: 2,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(24),
                                        ),
                                      ),
                                      onPressed: () =>
                                          context.pushNamed('LoginPage'),
                                      child: const Text(
                                        'Login',
                                        style: TextStyle(
                                          fontSize: 15.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: SizedBox(
                                    height: 50,
                                    child: OutlinedButton(
                                      style: OutlinedButton.styleFrom(
                                        backgroundColor: Colors.white,
                                        foregroundColor: _verde,
                                        side: const BorderSide(
                                          color: _verde,
                                          width: 1.5,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(24),
                                        ),
                                      ),
                                      onPressed: () => context
                                          .pushNamed('CadastroPessoalPage'),
                                      child: const Text(
                                        'Cadastro',
                                        style: TextStyle(
                                          fontSize: 15.5,
                                          fontWeight: FontWeight.w700,
                                        ),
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
            ],
          );
        },
      ),
    );
  }
}
