import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;

class _OtpEntry {
  const _OtpEntry({
    required this.code,
    required this.expiresAt,
  });

  final String code;
  final DateTime expiresAt;
}

/// Serviço singleton de envio e validação de código OTP de 6 dígitos
/// via API transacional do Brevo (substituindo o SendGrid sem créditos no Xano).
class BrevoOtpService {
  BrevoOtpService._internal();

  static final BrevoOtpService _instance = BrevoOtpService._internal();
  static BrevoOtpService get instance => _instance;
  factory BrevoOtpService() => _instance;

  static const String _brevoEndpoint = 'https://api.brevo.com/v3/smtp/email';
  static const String _brevoApiKey =
      String.fromEnvironment('BREVO_API_KEY', defaultValue: '');
  static const String _senderName = 'Sabor Local';
  static const String _senderEmail = 'ionebielcastro@gmail.com';
  static const Duration _validadeCodigo = Duration(minutes: 10);

  static final RegExp _emailRegex =
      RegExp(r'^[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$');

  final Map<String, _OtpEntry> _codigosAtivos = <String, _OtpEntry>{};

  String _normalizarEmail(String email) => email.trim().toLowerCase();

  String _gerarCodigo6Digitos() {
    final rng = Random.secure();
    final numero = 100000 + rng.nextInt(900000);
    return numero.toString();
  }

  String _montarHtmlEmail({
    required String codigo,
    required bool ehRedefinicaoSenha,
  }) {
    final titulo = ehRedefinicaoSenha
        ? 'Redefinição de senha'
        : 'Confirme seu e-mail';
    final subtitulo = ehRedefinicaoSenha
        ? 'Recebemos sua solicitação para redefinir a senha da sua conta no Sabor Local. Use o código abaixo para continuar:'
        : 'Falta pouco para concluir seu cadastro no Sabor Local! Digite o código abaixo no aplicativo para confirmar seu e-mail:';

    return '''
<!DOCTYPE html>
<html lang="pt-BR">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
</head>
<body style="margin:0;padding:0;background-color:#F6F7F9;font-family:-apple-system,BlinkMacSystemFont,'Segoe UI',Roboto,Helvetica,Arial,sans-serif;">
  <table role="presentation" width="100%" cellspacing="0" cellpadding="0" style="background-color:#F6F7F9;padding:32px 16px;">
    <tr>
      <td align="center">
        <table role="presentation" width="100%" cellspacing="0" cellpadding="0" style="max-width:520px;background-color:#FFFFFF;border-radius:20px;overflow:hidden;box-shadow:0 6px 24px rgba(17,24,39,0.06);">
          <tr>
            <td style="background-color:#1B3B1A;padding:28px 28px 24px 28px;text-align:center;">
              <div style="font-size:26px;font-weight:900;letter-spacing:-0.5px;color:#FFFFFF;">
                Sabor <span style="color:#E89B25;">Local</span>.
              </div>
              <div style="margin-top:6px;font-size:13px;color:rgba(255,255,255,0.82);font-weight:500;">
                Comida mineira artesanal na sua porta
              </div>
            </td>
          </tr>
          <tr>
            <td style="padding:30px 28px 28px 28px;">
              <h1 style="margin:0 0 10px 0;font-size:20px;font-weight:800;color:#111827;text-align:center;">
                $titulo
              </h1>
              <p style="margin:0 0 24px 0;font-size:14.5px;line-height:1.55;color:#4B5563;text-align:center;">
                $subtitulo
              </p>
              <div style="background-color:#FFF8EB;border:1.5px solid #E89B25;border-radius:16px;padding:20px 16px;text-align:center;margin:0 0 22px 0;">
                <div style="font-size:11.5px;font-weight:700;letter-spacing:1.2px;text-transform:uppercase;color:#1B3B1A;margin-bottom:8px;">
                  Seu código de verificação
                </div>
                <div style="font-size:36px;font-weight:900;letter-spacing:8px;color:#1B3B1A;font-variant-numeric:tabular-nums;">
                  $codigo
                </div>
              </div>
              <p style="margin:0;font-size:12.5px;line-height:1.5;color:#6B7280;text-align:center;">
                Este código expira em <strong>10 minutos</strong>. Se você não solicitou este e-mail, basta ignorá-lo com segurança.
              </p>
            </td>
          </tr>
          <tr>
            <td style="background-color:#F6F7F9;padding:16px 24px;text-align:center;border-top:1px solid #ECEEF2;">
              <span style="font-size:12px;color:#6B7280;">
                © Sabor Local • Atendimento (11) 96207-4458
              </span>
            </td>
          </tr>
        </table>
      </td>
    </tr>
  </table>
</body>
</html>
''';
  }

  /// Gera um código OTP de 6 dígitos com validade de 10 minutos, salva em memória
  /// vinculado ao e-mail normalizado e dispara o e-mail real via API do Brevo.
  /// Retorna `null` em caso de sucesso ou uma mensagem de erro amigável.
  Future<String?> sendCode(
    String email, {
    bool ehRedefinicaoSenha = false,
  }) async {
    final emailNorm = _normalizarEmail(email);
    if (emailNorm.isEmpty || !_emailRegex.hasMatch(emailNorm)) {
      return 'Informe um endereço de e-mail válido.';
    }

    final codigo = _gerarCodigo6Digitos();
    final expiresAt = DateTime.now().add(_validadeCodigo);

    try {
      final response = await http
          .post(
            Uri.parse(_brevoEndpoint),
            headers: const {
              'api-key': _brevoApiKey,
              'content-type': 'application/json',
              'accept': 'application/json',
            },
            body: jsonEncode({
              'sender': {
                'name': _senderName,
                'email': _senderEmail,
              },
              'to': [
                {'email': emailNorm},
              ],
              'subject': 'Seu código de verificação - Sabor Local',
              'htmlContent': _montarHtmlEmail(
                codigo: codigo,
                ehRedefinicaoSenha: ehRedefinicaoSenha,
              ),
            }),
          )
          .timeout(const Duration(seconds: 20));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        _codigosAtivos[emailNorm] = _OtpEntry(
          code: codigo,
          expiresAt: expiresAt,
        );
        return null;
      }

      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map) {
          final msg = (decoded['message'] ?? '').toString().trim();
          if (msg.isNotEmpty) {
            return 'Não foi possível enviar o código ($msg). Tente novamente.';
          }
        }
      } catch (_) {}

      return 'Não foi possível enviar o código agora. Verifique o e-mail e tente novamente.';
    } catch (_) {
      return 'Sem conexão no momento. Verifique sua internet e tente novamente.';
    }
  }

  /// Retorna `true` se o código de 6 dígitos coincidir com o armazenado para o e-mail
  /// e ainda estiver dentro do prazo de validade de 10 minutos.
  bool verifyCode(String email, String code) {
    final emailNorm = _normalizarEmail(email);
    final codigoLimpo = code.replaceAll(RegExp(r'\D'), '').trim();
    if (emailNorm.isEmpty || codigoLimpo.length != 6) {
      return false;
    }

    final entry = _codigosAtivos[emailNorm];
    if (entry == null) {
      return false;
    }

    if (DateTime.now().isAfter(entry.expiresAt)) {
      _codigosAtivos.remove(emailNorm);
      return false;
    }

    if (entry.code != codigoLimpo) {
      return false;
    }

    _codigosAtivos.remove(emailNorm);
    return true;
  }
}
