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

/// Ilustração vetorial limpa do entregador sorridente pilotando a moto
/// verde Sabor Mineiro (#1B3B1A) com baú térmico e detalhes em dourado (#E89B25).
class MotoSaborMineiroIllustration extends StatelessWidget {
  const MotoSaborMineiroIllustration({
    super.key,
    this.width = 148,
    this.height = 118,
    this.sobreFundoEscuro = true,
  });

  final double? width;
  final double? height;
  final bool sobreFundoEscuro;

  @override
  Widget build(BuildContext context) {
    final w = width ?? 148;
    final h = height ?? 118;
    return SizedBox(
      width: w,
      height: h,
      child: CustomPaint(
        size: Size(w, h),
        painter: _MotoSaborMineiroPainter(sobreFundoEscuro: sobreFundoEscuro),
      ),
    );
  }
}

class _MotoSaborMineiroPainter extends CustomPainter {
  const _MotoSaborMineiroPainter({required this.sobreFundoEscuro});

  final bool sobreFundoEscuro;

  static const Color _verdePrincipal = Color(0xFF1B3B1A);
  static const Color _verdeClaro = Color(0xFF2D602B);
  static const Color _verdeClaroDestaque = Color(0xFF3E7B3B);
  static const Color _dourado = Color(0xFFE89B25);
  static const Color _douradoClaro = Color(0xFFF6C468);
  static const Color _pneu = Color(0xFF142118);
  static const Color _aro = Color(0xFFE5ECE6);
  static const Color _pele = Color(0xFFF4C095);
  static const Color _peleSombra = Color(0xFFE2A679);

  @override
  void paint(Canvas canvas, Size size) {
    final double sx = size.width / 220.0;
    final double sy = size.height / 172.0;
    final double scale = sx < sy ? sx : sy;
    final double ox = (size.width - 220.0 * scale) * 0.5;
    final double oy = (size.height - 172.0 * scale) * 0.5;

    canvas.save();
    canvas.translate(ox, oy);
    canvas.scale(scale, scale);

    // 1. Linhas sutis de velocidade + sombra no chão
    final speedPaint = Paint()
      ..color = sobreFundoEscuro
          ? Colors.white.withValues(alpha: 0.24)
          : _verdePrincipal.withValues(alpha: 0.14)
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(6, 76), const Offset(28, 76), speedPaint);
    canvas.drawLine(const Offset(14, 92), const Offset(34, 92), speedPaint);
    canvas.drawLine(const Offset(4, 108), const Offset(22, 108), speedPaint);

    final shadowPaint = Paint()
      ..color = sobreFundoEscuro
          ? Colors.black.withValues(alpha: 0.28)
          : _verdePrincipal.withValues(alpha: 0.12);
    canvas.drawOval(
      const Rect.fromLTWH(26, 149, 174, 15),
      shadowPaint,
    );

    // 2. Rodas traseira e dianteira
    void drawWheel(Offset center) {
      canvas.drawCircle(center, 22, Paint()..color = _pneu);
      canvas.drawCircle(
        center,
        14.5,
        Paint()
          ..color = sobreFundoEscuro ? Colors.white.withValues(alpha: 0.14) : _aro
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6,
      );
      canvas.drawCircle(center, 11.5, Paint()..color = _aro);
      canvas.drawCircle(center, 5.5, Paint()..color = _dourado);
      canvas.drawCircle(center, 2.5, Paint()..color = _verdePrincipal);
    }

    drawWheel(const Offset(64, 134));
    drawWheel(const Offset(170, 134));

    // 3. Baú térmico de entrega (Sabor Mineiro) com alça e selo dourado
    final boxRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(28, 56, 56, 46),
      const Radius.circular(11),
    );
    canvas.drawRRect(
      boxRect,
      Paint()..color = sobreFundoEscuro ? _verdeClaro : _verdePrincipal,
    );
    // Tampa do baú em dourado
    final lidPath = Path()
      ..addRRect(
        RRect.fromLTRBAndCorners(
          28,
          56,
          84,
          71,
          topLeft: const Radius.circular(11),
          topRight: const Radius.circular(11),
        ),
      );
    canvas.drawPath(lidPath, Paint()..color = _dourado);
    // Borda crisp do baú
    canvas.drawRRect(
      boxRect,
      Paint()
        ..color = Colors.white.withValues(alpha: sobreFundoEscuro ? 0.85 : 0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
    // Selo circular dourado na lateral do baú
    canvas.drawCircle(const Offset(56, 86), 9.5, Paint()..color = _dourado);
    canvas.drawCircle(
      const Offset(56, 86),
      5.0,
      Paint()..color = _verdePrincipal,
    );
    // Rack do baú
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(34, 101, 46, 5.5),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFF0E210E),
    );

    // 4. Escapamento discreto
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(36, 128, 30, 7.5),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFF8FA395),
    );

    // 5. Corpo / carenagem da scooter verde com faixa dourada
    final bodyPath = Path()
      ..moveTo(46, 118)
      ..quadraticBezierTo(60, 98, 96, 102)
      ..lineTo(132, 102)
      ..quadraticBezierTo(148, 102, 152, 82)
      ..lineTo(164, 82)
      ..quadraticBezierTo(182, 92, 186, 124)
      ..quadraticBezierTo(174, 114, 158, 122)
      ..lineTo(144, 134)
      ..lineTo(86, 134)
      ..quadraticBezierTo(74, 114, 52, 122)
      ..close();
    canvas.drawPath(
      bodyPath,
      Paint()..color = sobreFundoEscuro ? _verdeClaroDestaque : _verdePrincipal,
    );
    canvas.drawPath(
      bodyPath,
      Paint()
        ..color = Colors.white.withValues(alpha: sobreFundoEscuro ? 0.72 : 0.16)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );

    // Detalhe faixa dourada na carenagem
    final stripePath = Path()
      ..moveTo(64, 113)
      ..quadraticBezierTo(92, 107, 136, 111)
      ..lineTo(134, 117)
      ..quadraticBezierTo(94, 114, 66, 119)
      ..close();
    canvas.drawPath(stripePath, Paint()..color = _dourado);

    // Para-lama dianteiro
    final fenderPath = Path()
      ..moveTo(152, 121)
      ..quadraticBezierTo(171, 105, 192, 120)
      ..quadraticBezierTo(172, 114, 154, 125)
      ..close();
    canvas.drawPath(fenderPath, Paint()..color = _dourado);

    // Banco escuro
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(80, 94, 46, 11),
        const Radius.circular(6),
      ),
      Paint()..color = _pneu,
    );

    // Coluna do guidão + farol brilhante
    final stemPath = Path()
      ..moveTo(152, 84)
      ..lineTo(145, 58)
      ..lineTo(154, 56)
      ..lineTo(163, 84)
      ..close();
    canvas.drawPath(
      stemPath,
      Paint()..color = sobreFundoEscuro ? _verdeClaro : _verdePrincipal,
    );
    // Farol dourado + feixe de luz suave
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(160, 66, 14, 12),
        const Radius.circular(6),
      ),
      Paint()..color = _douradoClaro,
    );
    final beamPath = Path()
      ..moveTo(174, 68)
      ..lineTo(208, 56)
      ..lineTo(208, 86)
      ..lineTo(174, 76)
      ..close();
    canvas.drawPath(
      beamPath,
      Paint()..color = _douradoClaro.withValues(alpha: 0.22),
    );
    // Manopla do guidão
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(137, 56, 16, 6.5),
        const Radius.circular(3.5),
      ),
      Paint()..color = _pneu,
    );

    // 6. Entregador sorridente com jaqueta clara/verde e capacete dourado/verde
    // Perna / calça
    final legPath = Path()
      ..moveTo(106, 94)
      ..lineTo(128, 100)
      ..lineTo(136, 126)
      ..lineTo(124, 127)
      ..lineTo(118, 108)
      ..lineTo(96, 102)
      ..close();
    canvas.drawPath(legPath, Paint()..color = const Color(0xFF1E293B));
    // Tênis
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(122, 124, 21, 9),
        const Radius.circular(4.5),
      ),
      Paint()..color = Colors.white,
    );

    // Tronco / jaqueta estilizada
    final torsoPath = Path()
      ..moveTo(95, 96)
      ..quadraticBezierTo(90, 62, 110, 52)
      ..lineTo(127, 56)
      ..quadraticBezierTo(124, 78, 118, 96)
      ..close();
    canvas.drawPath(
      torsoPath,
      Paint()..color = Colors.white,
    );
    // Colete verde Sabor Mineiro por cima da camisa
    final vestPath = Path()
      ..moveTo(96, 94)
      ..quadraticBezierTo(94, 66, 110, 56)
      ..lineTo(123, 59)
      ..quadraticBezierTo(120, 78, 116, 94)
      ..close();
    canvas.drawPath(vestPath, Paint()..color = _verdePrincipal);
    // Faixa reflexiva dourada no colete
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(98, 79, 20, 4.5),
        const Radius.circular(2.2),
      ),
      Paint()..color = _dourado,
    );

    // Braço segurando o guidão
    final armPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 9.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final armPath = Path()
      ..moveTo(116, 62)
      ..quadraticBezierTo(128, 70, 143, 60);
    canvas.drawPath(armPath, armPaint);
    // Mão no guidão
    canvas.drawCircle(const Offset(144, 60), 5.2, Paint()..color = _pele);

    // Pescoço e rosto sorridente
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(111, 44, 9, 11),
        const Radius.circular(4),
      ),
      Paint()..color = _peleSombra,
    );
    canvas.drawCircle(const Offset(118, 36), 13.5, Paint()..color = _pele);

    // Olho e sorriso simpático
    canvas.drawCircle(
      const Offset(124.5, 35.5),
      1.8,
      Paint()..color = _pneu,
    );
    final smilePaint = Paint()
      ..color = _pneu
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.9
      ..strokeCap = StrokeCap.round;
    final smilePath = Path()
      ..moveTo(121.5, 41.2)
      ..quadraticBezierTo(125.0, 44.0, 128.0, 40.8);
    canvas.drawPath(smilePath, smilePaint);

    // Capacete verde + faixa dourada + viseira elevada
    final helmetPath = Path()
      ..moveTo(103, 38)
      ..quadraticBezierTo(102, 18, 120, 19)
      ..quadraticBezierTo(133, 20, 134, 31)
      ..lineTo(120, 31)
      ..quadraticBezierTo(112, 32, 110, 42)
      ..close();
    canvas.drawPath(helmetPath, Paint()..color = _dourado);
    // Cúpula superior verde do capacete
    final helmetTop = Path()
      ..moveTo(105, 33)
      ..quadraticBezierTo(105, 19, 120, 20)
      ..quadraticBezierTo(130, 21, 132, 28)
      ..lineTo(105, 33)
      ..close();
    canvas.drawPath(helmetTop, Paint()..color = _verdePrincipal);
    // Aba da viseira
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(121, 26, 15, 4.5),
        const Radius.circular(2.5),
      ),
      Paint()..color = Colors.white,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MotoSaborMineiroPainter oldDelegate) =>
      oldDelegate.sobreFundoEscuro != sobreFundoEscuro;
}
